import QtQuick
import QtQuick.Controls

import qs.theme

Rectangle {
    id: root
    anchors.horizontalCenter: parent.horizontalCenter

    color: Theme.black
    border.color: Theme.focus
    border.width: 2
    radius: 16
    clip: true
    height: 64

    width: osd.open ? control.implicitWidth + 32 : 0
    y: osd.open ? 0 : -height

    property color bg: Theme.accent
    property string icon
    property var value
    property string message

    ProgressBar {
        id: control
        visible: root.value != null
        anchors.centerIn: parent
        from: 0
        to: 125
        value: root.value > 0 ? root.value + 25 : 0

        background: Rectangle {
            implicitWidth: 180
            implicitHeight: 40
            radius: height / 2
            color: Qt.color(root.bg).darker(3)
            border.color: root.bg
            border.width: 2
        }

        contentItem: Item {

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 4
                width: control.visualPosition * parent.width - 8
                height: parent.height - 8
                radius: height / 2
                color: root.bg

                Behavior on width {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }
    }

    Text {
        id: icon
        x: root.value * 1.4 + 20
        y: control.height / 2 - 4
        z: 1
        text: root.icon
        color: root.value == 0 || root.value == null ? root.bg : Theme.black
        font.family: "Material Symbols Rounded"
        font.pixelSize: 28
        verticalAlignment: Text.AlignVCenter

        Behavior on x {
            NumberAnimation {
                duration: 200
                easing.type: Easing.InOutQuad
            }
        }
    }

    Text {
        id: message
        text: root.message
        color: root.bg
        x: 72
        y: 16
        font.pixelSize: 24
    }

    Behavior on y {
        NumberAnimation {
            duration: 250
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on width {
        NumberAnimation {
            duration: 200
            easing.type: Easing.InOutBounce
        }
    }
}
