from __future__ import annotations

import shiboken2
from loguru import logger
from pathlib import Path
from typing import Union

from PySide2.QtCore import QCoreApplication, QEvent, QObject, Property, QTimer, Signal, Slot

from RinUI import RinUIWindow
from src.core.storage.directories import CW_PATH, DEFAULT_THEME
from src.core.plaza import MarkdownRenderBridge, PlazaBridge, TutorialRecommendationsBridge
from src.core.plugin.bridge import PluginBackendBridge


_pending_releases = set()
_layout_teardown_guard = None


class _Qt515LayoutTeardownGuard(QObject):
    """Intercept DeferredDelete on Qt Quick subtrees to prevent QTBUG-87336.

    Handles both top-level window closes and dynamic QML teardowns (StackView
    page replacements, Loader unloads, Repeater/ListView delegate destruction).
    """

    def eventFilter(self, watched: QObject, event: QEvent) -> bool:
        if (
            event.type() == QEvent.DeferredDelete
            and watched is not None
            and shiboken2.isValid(watched)
            and (
                watched.inherits("QQuickItem")
                or watched.inherits("QQuickWindow")
                or watched.inherits("QQuickPopup")
            )
        ):
            _teardown_control_layouts(watched)
        return False


def _install_layout_teardown_guard() -> None:
    global _layout_teardown_guard
    app = QCoreApplication.instance()
    if app is None:
        return
    if _layout_teardown_guard is not None and shiboken2.isValid(_layout_teardown_guard):
        return
    _layout_teardown_guard = _Qt515LayoutTeardownGuard(app)
    app.installEventFilter(_layout_teardown_guard)


def _teardown_control_layouts(root: QObject) -> None:
    """Work around Qt 5.15.2 QTBUG-87336 during QQuickWindow teardown.

    In Qt 5.15, when a QQuickPopup / QQuickDialog owns a QQuickLayout as its
    direct contentItem, QQuickControl::~QQuickControl partially destroys its
    private state before QObjectPrivate::deleteChildren deletes the layout; the
    layout destructor then calls setImplicitSize() ->
    QQuickControlPrivate::updateImplicitContentWidth() on the half-destructed
    popupItem and segfaults. Detaching the contentItem via setProperty() while
    the popup is still alive lets Qt cleanly unregister its item-change
    listeners without disturbing Menu/MenuItem controls.
    """
    seen: set[int] = set()
    controls: list[QObject] = []

    def _walk(obj: QObject) -> None:
        if obj is None or not shiboken2.isValid(obj):
            return
        try:
            ptr = int(shiboken2.getCppPointer(obj)[0])
        except (RuntimeError, TypeError, IndexError):
            return
        if ptr in seen:
            return
        seen.add(ptr)
        for child in list(obj.children()):
            _walk(child)
        if hasattr(obj, "childItems"):
            try:
                for child in list(obj.childItems()):
                    _walk(child)
            except RuntimeError:
                pass
        if hasattr(obj, "contentItem") and callable(obj.contentItem):
            try:
                ci = obj.contentItem()
                if isinstance(ci, QObject):
                    _walk(ci)
            except RuntimeError:
                pass
        for prop_name in ("contentItem", "popupItem", "header", "footer", "background", "currentItem"):
            try:
                sub = obj.property(prop_name)
                if isinstance(sub, QObject):
                    _walk(sub)
            except RuntimeError:
                pass
        if obj.inherits("QQuickPopup") or (
            obj.inherits("QQuickControl")
            and not obj.inherits("QQuickMenuItem")
            and not obj.inherits("QQuickItemDelegate")
        ):
            controls.append(obj)

    _walk(root)
    for ctrl in controls:
        if not shiboken2.isValid(ctrl):
            continue
        try:
            content_item = ctrl.property("contentItem")
            if (
                isinstance(content_item, QObject)
                and shiboken2.isValid(content_item)
                and content_item.inherits("QQuickLayout")
            ):
                ctrl.setProperty("contentItem", None)
        except RuntimeError:
            pass


class ReleasableWindow(RinUIWindow):
    def __init__(self, central):
        # Auxiliary windows own their engine. Sharing the main engine couples
        # root-object creation and context lifetime across unrelated windows.
        super().__init__(shared_engine=False)
        _install_layout_teardown_guard()
        self.central = central
        self.central.setup_qml_context(self)
        self.central.retranslate.connect(self.engine.retranslate)
        self._retranslate_connected = True
        self._released = False
        self._theme_window_handles: tuple[int, ...] = ()

        # RinUI's ThemeManager is a process-wide singleton. RinUIWindow connects
        # it once per window, so window churn otherwise accumulates duplicate
        # aboutToQuit callbacks. AppCentral owns the single shutdown call.
        app = QCoreApplication.instance()
        if app:
            try:
                app.aboutToQuit.disconnect(self.theme_manager.clean_up)
            except (RuntimeError, TypeError):
                pass
        logger.info("ReleasableWindow created")

    @property
    def is_released(self) -> bool:
        return self._released

    def load(self, qml_path: Union[str, Path] = None) -> None:
        super().load(qml_path)
        self._theme_window_handles = tuple(int(window.winId()) for window in self.windows)

    def release(self):
        if self._released:
            return
        self._released = True

        if self._retranslate_connected:
            try:
                self.central.retranslate.disconnect(self.engine.retranslate)
            except (RuntimeError, TypeError):
                pass
            self._retranslate_connected = False

        app = QCoreApplication.instance()
        if app and self.win_event_filter:
            app.removeNativeEventFilter(self.win_event_filter)
            self.win_event_filter = None
        if self.win_event_manager:
            self.win_event_manager.set_windows([])

        for handle in self._theme_window_handles:
            self.theme_manager.remove_window(handle)
        self._theme_window_handles = ()

        # Keep a strong reference to self (and self.engine) until Qt finishes
        # tearing down root_window and the private QQmlApplicationEngine.
        # Otherwise, dropping the last Python reference to a ReleasableWindow
        # right after release() would synchronously C++-delete self.engine
        # while root_window is still queued for deleteLater().
        _pending_releases.add(self)

        root_window = getattr(self, "root_window", None)
        cleanup_after_root = False
        if root_window and shiboken2.isValid(root_window):
            root_window.hide()
            root_window.releaseResources()
            _teardown_control_layouts(root_window)
            try:
                root_window.destroyed.connect(self._schedule_engine_cleanup)
                cleanup_after_root = True
            except (RuntimeError, TypeError):
                cleanup_after_root = False
            root_window.deleteLater()
        self.root_window = None
        self.windows = []

        logger.info("ReleasableWindow released")
        if not cleanup_after_root:
            self._schedule_engine_cleanup()

    def _schedule_engine_cleanup(self, _obj=None):
        QTimer.singleShot(0, self._cleanup_engine)

    def _cleanup_engine(self):
        # Defer engine teardown until after root_window has been destroyed so
        # QQuickWindow/TableView children never reference a freed QQmlEngine.
        engine = getattr(self, "engine", None)
        if engine is not None and shiboken2.isValid(engine):
            try:
                engine.destroyed.connect(self._finalize_release)
                engine.deleteLater()
                return
            except RuntimeError:
                pass
        self._finalize_release()

    def _finalize_release(self, _obj=None):
        _pending_releases.discard(self)


class Settings(ReleasableWindow, QObject):
    extraSettingsChanged = Signal()

    def __init__(self, parent):
        super().__init__(parent)
        self.bridge = PluginBackendBridge()

        self.engine.addImportPath(str(DEFAULT_THEME))
        self.engine.rootContext().setContextProperty(
            "UtilsBackend", self.central.utils_backend
        )
        self.engine.rootContext().setContextProperty(
            "UpdaterBridge", self.central.updater_bridge
        )
        self.engine.rootContext().setContextProperty("PluginBackendBridge", self.bridge)
        self.engine.rootContext().setContextProperty("Settings", self)
        self.extra_settings = []

        self.load(CW_PATH / "Windows" / "Settings.qml")
        logger.info("Settings window initialized")


class Editor(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)

        self.load(CW_PATH / "Windows" / "Editor.qml")


class PluginPlaza(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)
        self.plaza_bridge = PlazaBridge(self.central.configs)
        self.markdown_render_bridge = MarkdownRenderBridge()

        self.engine.rootContext().setContextProperty("PlazaBridge", self.plaza_bridge)
        self.engine.rootContext().setContextProperty("MarkdownRenderBridge", self.markdown_render_bridge)

        self.load(CW_PATH / "Windows" / "PluginPlaza.qml")

    def release(self):
        if self.is_released:
            return
        try:
            self.plaza_bridge.shutdown()
        finally:
            super().release()


class Tutorial(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)
        from RinUI import Theme
        self.setTheme(Theme.Auto)
        self.recommendations_bridge = TutorialRecommendationsBridge(self.central.configs)
        self.engine.rootContext().setContextProperty(
            "TutorialRecommendationsBridge", self.recommendations_bridge
        )

        self.load(CW_PATH / "Windows" / "Tutorial.qml")

    def release(self):
        if self.is_released:
            return
        try:
            self.recommendations_bridge.shutdown()
        finally:
            super().release()


class WhatsNew(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)
        self.engine.rootContext().setContextProperty(
            "UtilsBackend", self.central.utils_backend
        )

        self.load(CW_PATH / "Windows" / "WhatsNew.qml")


class CheckSingleInstanceDialog(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)

        self.load(
            CW_PATH
            / "Components"
            / "dialogs"
            / "CheckSingleInstanceDialog.qml"
        )


class ClassSwapWindow(ReleasableWindow):
    """换课窗口。

    与 :class:`src.core.windows.problem_report.ProblemReport` 属于同一类窗口：
    普通窗口，可拖动、可被 Alt+Tab / 任务栏选中，且不置顶。QML 根窗口默认隐藏
    （``visible: false``），由 :meth:`AppWindowManager.open` 统一显示并激活，
    关闭时由 ``WindowManager.closeClassSwap()`` 释放，因此可以反复打开。
    """

    def __init__(self, parent):
        super().__init__(parent)

        self.load(
            CW_PATH
            / "Components"
            / "dialogs"
            / "ClassSwapDialog.qml"
        )
        logger.info("Class swap window QML requested")


class ClassSwapRestoreDialog(ReleasableWindow):
    def __init__(self, parent):
        super().__init__(parent)

        self.load(
            CW_PATH
            / "Components"
            / "dialogs"
            / "ClassSwapRestoreDialog.qml"
        )


class ThemeLoadErrorDialog(ReleasableWindow, QObject):
    failedThemeIdChanged = Signal(str)
    recoveredChanged = Signal(bool)

    def __init__(self, parent):
        super().__init__(parent)
        self._failed_theme_id = ""
        self._recovered = True
        self._show_when_ready = False
        self.engine.rootContext().setContextProperty("ThemeLoadErrorDialog", self)
        self.engine.objectCreated.connect(self._on_object_created)
        # Note: Do not connect QQmlEngine.warnings directly in PySide2 5.15,
        # as Shiboken2 can deadlock on QList<QQmlError> emission during engine.load().
        self.load(
            CW_PATH
            / "Components"
            / "dialogs"
            / "ThemeLoadErrorDialog.qml"
        )
        logger.info("Theme load error dialog QML requested")

    @Property(str, notify=failedThemeIdChanged)
    def failedThemeId(self) -> str:
        return self._failed_theme_id

    @Property(bool, notify=recoveredChanged)
    def recovered(self) -> bool:
        return self._recovered

    @Slot(str, bool)
    def set_error_details(self, failed_theme_id: str, recovered: bool) -> None:
        self._failed_theme_id = failed_theme_id
        self._recovered = recovered
        self.failedThemeIdChanged.emit(failed_theme_id)
        self.recoveredChanged.emit(recovered)

    def show_when_ready(self) -> None:
        self._show_when_ready = True
        self._show_root_window()

    def _on_object_created(self, obj, url) -> None:
        if obj is not None:
            logger.info("Theme load error dialog root object created")
            self._show_root_window()

    def _on_qml_warnings(self, warnings) -> None:
        for warning in warnings:
            logger.error(
                "Theme load error dialog QML warning: {}",
                warning.description(),
            )

    def _show_root_window(self) -> None:
        if not self._show_when_ready or not self.root_window:
            return
        logger.info("Showing theme load error dialog window")
        self.root_window.show()
        self.root_window.raise_()
        self.root_window.requestActivate()
