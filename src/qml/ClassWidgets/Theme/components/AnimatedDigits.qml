// AnimatedDigit.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import ClassWidgets.Theme 1.0
import RinUI 1.0

Rectangle {
    id: root
    color: "transparent"

    property string value: ""
    property string oldValue: ""
    property double progress: 1  // 0-1
    property int duration: 700
    property real scaleFactor: Configs.data.preferences.scale_factor || 1.0
    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software

    property alias font: oldDigit.font
    implicitWidth: Math.max(oldDigit.width, newDigit.width)
    implicitHeight: Math.max(oldDigit.height, newDigit.height)

    Title {
        id: oldDigit
        text: root.oldValue
        anchors.centerIn: parent
        opacity: 0
        layer.enabled: root.shaderSupported
        layer.effect: null
        layer.textureSize: Qt.size(width * scaleFactor * 4,
                               height * scaleFactor * 4)
    }

    LinearGradient  {
        id: oldDigitGradient
        anchors.fill: oldDigit
        visible: root.shaderSupported
        source: oldDigit
        gradient: Gradient {
            GradientStop { position: 0; color: oldDigit.color }
            GradientStop {
                position: 0.8 - progress;
                color: Utils.alpha(oldDigit.color, Math.max(0, 1 - progress * 2))
            }
            GradientStop { position: 0.9 - progress; color: Utils.alpha(oldDigit.color, 0) }
            GradientStop { position: 1 - progress; color: Utils.alpha(oldDigit.color, 0) }
        }
    }

    Title {
        id: newDigit
        text: root.value
        anchors.centerIn: parent
        opacity: root.shaderSupported ? 0 : 1
        font: oldDigit.font
        layer.enabled: root.shaderSupported
        layer.effect: null
        layer.textureSize: Qt.size(width * scaleFactor * 4, 
                               height * scaleFactor * 4)
    }

    LinearGradient  {
        id: newDigitGradient
        anchors.fill: newDigit
        visible: root.shaderSupported
        opacity: progress * 3
        source: newDigit
        gradient: Gradient {
            GradientStop { position: 0.85 - progress; color: Utils.alpha(newDigit.color, 0) }
            GradientStop {
                position: 1 - progress;
                color: Utils.alpha(newDigit.color, Math.min(1, Math.max(0, progress * 2 - 0.5)))
            }
            GradientStop { position: 1; color: newDigit.color }
        }
    }

    onValueChanged: {
        if (!root.shaderSupported) {
            root.oldValue = root.value
            return
        }
        newDigitGradient.visible = true
        progressAnimation.start()
    }

    SequentialAnimation {
        id: progressAnimation
        NumberAnimation {
            target: root
            property: "progress"
            from: 0
            to: 1
            duration: root.duration
            easing.type: Easing.Bezier
            easing.bezierCurve: [ .51,.2,0,.44, 1, 1 ]
        }
        ScriptAction {
            script: {
                root.oldValue = root.value
                newDigitGradient.visible = false
            }
        }
    }
}
