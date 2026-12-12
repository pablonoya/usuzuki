import QtQuick
import QtQuick.Controls
import Quickshell.Services.UPower

import qs.theme

Item {
    id: battery
    height: 20
    width: 36
    property var modelData: UPower.devices.values.filter(device => device.isLaptopBattery)[0]
    property real charge: modelData?.percentage * 100 || 0

    property color colorByCharge: {
        if (battery.charge < 10)
            return Theme.red
        if (battery.charge < 15)
            return Theme.yellow
        if (battery.charge <= 25)
            return Theme.moon
        return Theme.green
    }

    Behavior on colorByCharge {
        ColorAnimation {
            duration: 400
            easing.type: Easing.InOutQuad
        }
    }

    ProgressBar {
        id: control
        anchors.centerIn: parent
        to: 100
        value: battery.charge
        width: 28
        height: 20

        background: Rectangle {
            color: Theme.background
            radius: 4
            border.color: battery.colorByCharge
        }

        contentItem: Item {
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: control.visualPosition * (parent.width - 6)
                height: parent.height - 6
                x: 3
                radius: 2
                color: battery.colorByCharge
                opacity: 0.4
            }
        }
    }

    Text {
        id: percentage
        anchors.centerIn: control
        opacity: 0
        text: Math.round(battery.charge)
        color: battery.colorByCharge
        z: 1
        font {
            family: Theme.font.family
            pixelSize: 14
            bold: true
        }

        Behavior on opacity {
            OpacityAnimator {
                duration: 100
            }
        }
    }

    Text {
        id: chargeIcon
        opacity: Number(battery.modelData?.timeToFull > 0)
        anchors.centerIn: control
        text: "\u{ea0b}"
        color: battery.colorByCharge
        renderType: Text.NativeRendering
        z: 1
        font {
            family: "Material Symbols Rounded"
            pixelSize: 18
            variableAxes: {
                "FILL": 1
            }
        }

        Behavior on opacity {
            OpacityAnimator {
                duration: 100
            }
        }
    }

    Text {
        anchors {
            left: control.right
            verticalCenter: control.verticalCenter
            leftMargin: -3
        }
        text: "◗"
        color: battery.colorByCharge
        font.pixelSize: 18
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: {
            percentage.opacity = 1
            chargeIcon.opacity = 0
        }
        onExited: {
            percentage.opacity = 0
            chargeIcon.opacity = Number(battery.modelData.timeToFull > 0)
        }
    }
}
