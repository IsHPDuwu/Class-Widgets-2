from PySide2.QtWidgets import QApplication

from src.core import QML_PATH
from src.core.windows.windows import ReleasableWindow


class DebuggerWindow(ReleasableWindow):
    def __init__(self, instance):
        super().__init__(instance)

        self.engine.rootContext().setContextProperty("AppCentral", instance)
        self.engine.rootContext().setContextProperty("UtilsBackend", instance.utils_backend)

        self.engine.addImportPath(str(QML_PATH))
        self.load(QML_PATH / "Debugger" / "MainWindow.qml")


if __name__ == "__main__":
    app = QApplication()
    # central = DebuggerCentral(None)
    window = DebuggerWindow(None)
    # es_window = EditScheduleWindow(None)
    app.exec_()
