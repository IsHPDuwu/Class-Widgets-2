import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import RinUI 1.0
import ClassWidgets.Theme 1.0

ColumnLayout {
    id: settingsLayout

    // 属性
    property var settings: null
    property string instanceId: ""

    spacing: 4
}
