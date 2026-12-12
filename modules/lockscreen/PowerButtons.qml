pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import qs.theme

WrapperRectangle {
    id: root
    margin: 4
    radius: 12
    color: Theme.background
    border.width: 2
    border.color: Theme.focus

    RowLayout {
        spacing: 4

        Repeater {
            model: [
                {
                    icon: "\u{ef44}",
                    label: "Suspend",
                    color: Theme.magenta,
                    cmd: ["systemctl", "suspend"]
                },
                {
                    icon: "\u{f053}",
                    label: "Reboot",
                    color: Theme.yellow,
                    cmd: ["systemctl", "reboot"]
                },
                {
                    icon: "\u{e9ba}",
                    label: "Logout",
                    color: Theme.blue,
                    cmd: ["hyprshutdown"]
                },
                {
                    icon: "\u{e8ac}",
                    label: "Shutdown",
                    color: Theme.red,
                    cmd: ["systemctl", "poweroff"]
                }
            ]

            Rectangle {
                required property var modelData

                width: 44
                height: 44
                radius: 8
                color: mouseArea.containsMouse ? modelData.color.darker(2) : Theme.background

                Text {
                    anchors.centerIn: parent
                    text: parent.modelData.icon
                    color: parent.modelData.color
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 28
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(parent.modelData.cmd)
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
        }
    }
}
