pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.theme
import qs.components
import qs.state

MaterialIconButton {
    id: powerButton
    text: "\u{e8c6}"
    pixelSize: 20
    padding: 2
    foreground: Theme.red
    backgroundColor: popupMenu.visible ? Theme.red.darker(2.2) : Theme.background
    hoverColor: Theme.red.darker(2.2)
    border.width: 2
    border.color: popupMenu.visible ? Theme.red : Theme.focus
    radius: popupMenu.visible ? 8 : height / 2
    onClicked: popupMenu.visible = !popupMenu.visible

    PopupWindow {
        id: popupMenu
        anchor {
            item: powerButton
            rect.x: 0
            rect.y: powerButton.height + 2
        }
        implicitHeight: menu.implicitHeight
        implicitWidth: menu.implicitWidth
        visible: false
        grabFocus: true
        color: "transparent"

        PopupMenu {
            id: menu
            radius: 12
            padding: 12
            itemSpacing: 0
            implicitWidth: 136

            Option {
                icon: "\u{e897}"
                label: "Lock"
                iconColor: Theme.green
                onClicked: GlobalState.screenLocked = true
            }
            Option {
                icon: "\u{ef44}"
                label: "Suspend"
                iconColor: Theme.magenta
                onClicked: Quickshell.execDetached(["systemctl", "suspend"])
            }
            Option {
                icon: "\u{e9ba}"
                label: "Logout"
                iconColor: Theme.blue
                onClicked: Quickshell.execDetached(["hyprshutdown"])
            }
            Option {
                icon: "\u{f053}"
                label: "Reboot"
                iconColor: Theme.yellow
                onClicked: Quickshell.execDetached(["systemctl", "reboot"])
            }
            Option {
                icon: "\u{e8ac}"
                label: "Shutdown"
                iconColor: Theme.red
                onClicked: Quickshell.execDetached(["systemctl", "poweroff"])
            }
        }
    }

    component Option: Rectangle {
        id: option
        property alias icon: icon.text
        property alias label: label.text
        property color iconColor
        signal clicked

        implicitHeight: row.implicitHeight + 12
        implicitWidth: 124
        color: Theme.black
        radius: mouseArea.pressed ? 12 : 8

        RowLayout {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 8

            spacing: 8

            Text {
                id: icon
                color: option.iconColor
                font.pixelSize: 20
                font.family: "Material Symbols Outlined"
                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }

            Text {
                id: label
                color: Theme.foreground
                font.family: Theme.font.family + " Medium"
                font.pixelSize: 16
                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }

        Behavior on radius {
            NumberAnimation {
                duration: 100
            }
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                parent.color = parent.iconColor
                icon.color = Theme.black
                label.color = Theme.black
            }
            onExited: {
                icon.color = parent.iconColor
                label.color = Theme.foreground
                parent.color = Theme.black
            }
            onClicked: {
                popupMenu.visible = false
                parent.clicked()
            }
        }
    }
}
