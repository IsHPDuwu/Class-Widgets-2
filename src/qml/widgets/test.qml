import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15 as QQW
import QtQuick.Layouts 1.15
import RinUI 1.0
import ClassWidgets.Theme 1.0


Widget {
    id: root
    text: qsTr("测试组件")

    RowLayout {
        anchors.centerIn: parent
        spacing: 10
        Icon {
            icon: "ic_fluent_symbols_20_regular"
        }
        Button {
            text: "Open"
            onClicked: backend.sayHello(settings.name)
        }
        // Title {
        //     id: randomText
        //     text: generateRandomText()
        // }
    }

    // Timer {
    //     interval: 1000
    //     running: true
    //     repeat: true
    //     onTriggered: randomText.text = generateRandomText()
    // }
    //
    // function generateRandomText() {
    //     const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    //     const length = Math.floor(Math.random() * 20)  // 随机长度 5~25
    //     let str = ""
    //     for (let i = 0; i < length; i++) {
    //         str += chars.charAt(Math.floor(Math.random() * chars.length))
    //     }
    //     return str
    // }
}