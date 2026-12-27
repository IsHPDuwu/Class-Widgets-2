import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15
import RinUI 1.0

Text {
    id: text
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
    layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
    layer.effect: DropShadow {
        horizontalOffset: 0
        verticalOffset: 3
        radius: 8
        samples: 17
        color: Utils.alpha("black", 0.25)
        transparentBorder: true
    }
}