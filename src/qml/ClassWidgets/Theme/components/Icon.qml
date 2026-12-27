import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


Icon {
    id: text
    readonly property bool miniMode: Configs.data.preferences.mini_mode
    size: miniMode? 22 : 28
}
