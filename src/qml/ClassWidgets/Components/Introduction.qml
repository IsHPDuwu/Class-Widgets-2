import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0

Frame {
    Layout.fillWidth: true
    padding: 24

    property alias source: image.source
    property alias title: titleLabel.text
    property alias description: descriptionLabel.text

    default property alias action: actionLayout.data

    RowLayout {
        anchors.fill: parent
        spacing: 24

        Image {
            id: image
            Layout.alignment: Qt.AlignCenter
            Layout.maximumWidth: 200
            Layout.maximumHeight: 150
            fillMode: Image.PreserveAspectFit
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 12
            id: actionLayout

            Text {
                id: titleLabel
                Layout.fillWidth: true
                typography: Typography.BodyLarge
            }
            Text {
                id: descriptionLabel
                Layout.fillWidth: true
            }
        }
    }
}