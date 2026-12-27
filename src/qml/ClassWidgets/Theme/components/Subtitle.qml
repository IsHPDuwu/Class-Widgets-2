import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


Text {
    id: text
    // font.pixelSize: 16
    // font.weight: 600
    opacity: 0.6

    font: {
        var f = AppCentral.getQFont(Configs.data.preferences.font, Utils.fontFamily)
        f.pixelSize = 16
        f.weight = AppCentral.cssFontWeightToQt(Configs.data.preferences.font_weight || 600)
        return f
    }
}
