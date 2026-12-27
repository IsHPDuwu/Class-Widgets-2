import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0

// IconPicker.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0

Popup {
    id: popup
    focus: true
    width: 400
    height: 350

    signal iconPicked(string name)

    property var allIcons: Object.keys(Utils.fontIconIndex)
    property string searchText: ""
    property var filteredIcons: allIcons.filter(function(name) {
        return name.toLowerCase().indexOf(searchText.toLowerCase()) !== -1
           && name.toLowerCase().endsWith("_regular")
    })

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6

        TextField {
            id: searchField
            placeholderText: qsTr("Search icon in English... (e.g. 'run' or 'book')")
            Layout.fillWidth: true
            onTextChanged: searchText = text
        }

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            cellWidth: 48
            cellHeight: 48
            model: filteredIcons

            ScrollBar.vertical: ScrollBar {}

            delegate: ToolButton {
                flat: true
                width: 48
                height: 48
                size: 22
                icon.name: modelData
                onClicked: {
                    popup.iconPicked(modelData)
                    popup.close()
                }

                ToolTip {
                    text: modelData
                    visible: hovered
                    delay: 250
                }
            }
        }
    }
}
