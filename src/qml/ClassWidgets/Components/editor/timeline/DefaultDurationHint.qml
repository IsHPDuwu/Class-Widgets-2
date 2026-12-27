import QtQuick 2.15
import RinUI 1.0

InfoBar {
    severity: Severity.Info
    timeout: 10000
    title: qsTranslate("Timeline", "Customize default durations")
    text: qsTranslate("Timeline", "Choose default durations for new classes, breaks, and activities to speed up editing.")

    customContent: Hyperlink {
        text: qsTranslate("Timeline", "Open Editor Settings")
        onClicked: {
            navigationView.push(PathManager.qml("pages/editor/Settings.qml"))
        }
    }
}
