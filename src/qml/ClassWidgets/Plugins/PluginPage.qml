import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import RinUI 1.0

FluentPage {
    id: settingsLayout

    // 属性
    property string pluginId
    property var backend: PluginBackendBridge.get_backend(pluginId)


    spacing: 4
}
