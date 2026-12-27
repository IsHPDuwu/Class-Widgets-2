import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


// Class Widgets 1 的副标题：除对齐方式外与默认 Subtitle 一致。
// Layout.fillWidth 让 subtitleArea 吃掉 header 的剩余宽度，
// horizontalAlignment 再把文字在这块宽度里居中。
Text {
    id: text
    opacity: 0.6

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignCenter
    horizontalAlignment: Qt.AlignHCenter

    font: {
        var f = AppCentral.getQFont(Configs.data.preferences.font, Utils.fontFamily)
        f.pixelSize = 16
        f.weight = AppCentral.cssFontWeightToQt(Configs.data.preferences.font_weight || 600)
        return f
    }
}
