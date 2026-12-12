import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

import qs.components
import qs.state
import qs.theme

RowLayout {
    spacing: 12

    Item {
        Layout.preferredWidth: 36
        Layout.preferredHeight: 36

        ClippingRectangle {
            id: pfp
            anchors.centerIn: parent
            width: 36
            height: 36
            radius: width / 2

            Image {
                source: "pfp.jpg"
                asynchronous: true
                antialiasing: true
                sourceSize.width: pfp.width
                sourceSize.height: pfp.height
            }
        }
    }

    Column {
        Layout.fillWidth: true

        Text {
            id: userinfo
            property string hostname
            text: `${Quickshell.env("USER")}@${hostname}`
            color: Theme.foreground
            font.family: Theme.font.family + " Medium"
            font.pixelSize: Theme.font.pixelSize

            FileView {
                path: "/proc/sys/kernel/hostname"
                onTextChanged: userinfo.hostname = this.text().trim()
            }
        }

        Text {
            id: uptime
            color: Theme.foreground
            font.family: Theme.font.family
            font.pixelSize: 14

            Process {
                id: uptimeProc
                command: ["uptime", "-p"]
                running: GlobalState.panelVisible
                stdout: StdioCollector {
                    onStreamFinished: uptime.text = this.text
                }
            }

            Timer {
                interval: 1000
                running: GlobalState.panelVisible
                repeat: GlobalState.panelVisible
                onTriggered: uptimeProc.running = true
            }
        }
    }

    MaterialIconButton {
        text: GlobalState.controlCenterIndex == 1 ? "\u{e8b8}" : "\u{f20c}"
        pixelSize: 20
        padding: 4
        rotation: GlobalState.controlCenterIndex == 1 ? 180 : 90
        hoverColor: Theme.focus
        backgroundColor: Theme.black
        onClicked: GlobalState.controlCenterIndex = GlobalState.controlCenterIndex == 1 ? 0 : 1
        Behavior on rotation {
            NumberAnimation {
                duration: 100
            }
        }
    }
}
