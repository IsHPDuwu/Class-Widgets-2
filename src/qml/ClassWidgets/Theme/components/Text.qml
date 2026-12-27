import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


Text {
    id: text

    property var baseFont: AppCentral.getQFont(
        Configs.data.preferences.font,
        Utils.fontFamily
    )

    font.family: baseFont.family
    font.weight: AppCentral.cssFontWeightToQt(Configs.data.preferences.font_weight || 600)
    font.pixelSize: px
}
