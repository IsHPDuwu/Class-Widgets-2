import QtQuick 2.15
import QtGraphicalEffects 1.15
import RinUI 1.0
import ClassWidgets.Easing 1.0


BaseWidget {
    id: root

    cornerRadius: Configs.data.preferences.widget_corner_radius
    backgroundColor: Theme.isDark()
        ? Utils.alpha("#1E1D22", 0.65)
        : Utils.alpha("#FBFAFF", 0.7)
    borderColor: Theme.isDark()
        ? Utils.alpha("#fff", 0.4)
        : Utils.alpha("#fff", 1)
    opacity: hovered ? 0.8 : 1

    backgroundArea: Item {
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            radius: root.cornerRadius
            color: root.backgroundColor
            opacity: Configs.data.preferences.opacity
        }

        Item {
            anchors.fill: parent
            opacity: Configs.data.preferences.opacity

            Rectangle {
                id: outerBorderSource
                anchors.fill: parent
                radius: root.cornerRadius
                layer.enabled: true
                layer.effect: LinearGradient {
                    start: Qt.point(0, 0)
                    end: Qt.point(0, height)
                    gradient: Gradient {
                        GradientStop { position: 0.00; color: Utils.alpha("#8d8d8d", 0.75) }
                        GradientStop { position: 1.00; color: Utils.alpha("#272727", 0.40) }
                    }
                }
            }

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: outerBorderSource.width
                    height: outerBorderSource.height
                    radius: outerBorderSource.radius
                    color: "transparent"
                    border.width: 1
                }
            }
            z: 99
        }

        Item {
            anchors.fill: parent
            anchors.margins: 1

            Rectangle {
                id: borderRect
                anchors.fill: parent
                radius: Math.max(root.cornerRadius - 1, 0)
                layer.enabled: true
                layer.effect: LinearGradient {
                    start: Qt.point(0, 0)
                    end: Qt.point(width, height)
                    gradient: Gradient {
                        GradientStop { position: 0; color: root.borderColor }
                        GradientStop { position: 0.5; color: Utils.alpha("#fff", 0) }
                        GradientStop { position: 0.6; color: Utils.alpha("#fff", 0) }
                        GradientStop { position: 1; color: root.borderColor }
                    }
                }
            }

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: borderRect.width
                    height: borderRect.height
                    radius: borderRect.radius
                    color: "transparent"
                    border.width: root.borderWidth
                }
            }
            opacity: Configs.data.preferences.opacity * 1.2
            z: 99
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 400
            easing.type: Easing.Bezier
            easing.bezierCurve: BezierCurve.liquidBack
        }
    }

    Behavior on height {
        NumberAnimation {
            duration: 400
            easing.type: Easing.Bezier
            easing.bezierCurve: BezierCurve.liquidBack
        }
    }

    Behavior on backgroundColor {
        ColorAnimation {
            duration: 350
            easing.type: Easing.OutQuint
        }
    }

    Behavior on borderColor {
        ColorAnimation {
            duration: 250
            easing.type: Easing.OutQuint
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 200
            easing.type: Easing.InOutQuad
        }
    }
}
