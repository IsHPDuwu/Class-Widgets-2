import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


Text {
    id: title
    readonly property bool miniMode: Configs.data.preferences.mini_mode
    property int px: miniMode? 20 : 28

    // font: {
    //     var f = AppCentral.getQFont(Configs.data.preferences.font, Utils.fontFamily)
    //     f.pixelSize = px
    //     f.weight = Configs.data.preferences.font_weight || 600
    //     return f
    // }
    property var baseFont: AppCentral.getQFont(
        Configs.data.preferences.font,
        Utils.fontFamily
    )

    font.family: baseFont.family
    font.weight: AppCentral.cssFontWeightToQt(Configs.data.preferences.font_weight || 600)
    font.pixelSize: px

    Behavior on px { NumberAnimation { duration: 400; easing.type: Easing.OutQuint } }
}
