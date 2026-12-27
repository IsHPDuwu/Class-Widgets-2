import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Plugins 1.0

SettingsLayout {
    SettingCard {
        Layout.fillWidth: true
        title: "Name"
        description: "Enter your name"

        TextField {
            id: textField
            text: settings.name

            onTextChanged: {
                settings.name = text
            }
        }
    }
}