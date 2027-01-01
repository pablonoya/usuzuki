import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

import qs.components
import qs.state
import qs.theme

Rectangle {
    id: bluetoothDetail
    visible: !!Bluetooth.defaultAdapter
    implicitHeight: bluetooth.menuOpened ? column.implicitHeight + 8 : 0
    implicitWidth: bluetooth.menuOpened ? column.implicitWidth + 8 : 0
    clip: true
    color: Theme.black
    radius: 12
    topRightRadius: 4
    border.color: Theme.focus

    Layout.leftMargin: 12
    Layout.rightMargin: 4

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 100
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 100
        }
    }

    component MenuButton: Button {
        id: menuButton
        property color foreground: Theme.foreground
        property color backgroundColor: "transparent"
        property color hoverForegroundColor: foreground
        property color hoverColor: Theme.focus
        property string symbol

        Layout.fillWidth: true

        contentItem: RowLayout {
            Text {
                text: menuButton.symbol
                color: menuButton.hovered ? menuButton.hoverForegroundColor : menuButton.foreground
                renderType: Text.NativeRendering
                font.family: "Material Symbols Rounded"
                font.pixelSize: 16
            }

            Text {
                text: menuButton.text
                color: menuButton.hovered ? menuButton.hoverForegroundColor : menuButton.foreground
                font.family: Theme.font.family + " Medium"
                font.pixelSize: 14

                Layout.fillWidth: true
            }
        }

        background: Rectangle {
            radius: 8
            color: menuButton.hovered ? menuButton.hoverColor : menuButton.backgroundColor

            Behavior on color {
                ColorAnimation {
                    duration: 100
                }
            }
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
    }

    component DeviceButton: Button {
        id: deviceButton
        leftPadding: 8
        rightPadding: 8
        onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()

        property color fg: Theme.foreground
        property color backgroundColor: Theme.black
        required property var modelData

        Layout.fillWidth: true

        contentItem: RowLayout {
            spacing: 8

            Image {
                Layout.alignment: Qt.AlignVCenter

                source: Quickshell.iconPath(modelData.icon)
                sourceSize {
                    width: 16
                    height: 16
                }
                layer.enabled: true
                layer.effect: MultiEffect {
                    colorization: 1
                    colorizationColor: deviceButton.fg
                }
            }

            ColumnLayout {
                spacing: 0

                RowLayout {
                    Text {
                        text: modelData.name
                        color: deviceButton.fg
                        font.family: Theme.font.family + " Medium"
                        elide: Text.ElideRight

                        Layout.fillWidth: true
                    }

                    Text {
                        visible: !!modelData.battery
                        text: parseInt(modelData.battery * 100) + "%"
                        color: deviceButton.fg
                        font.family: Theme.font.family + " Medium"
                    }
                }

                Text {
                    visible: [BluetoothDeviceState.Connecting, BluetoothDeviceState.Disconnecting].includes(modelData.state)
                    text: modelData.state === BluetoothDeviceState.Connecting ? "Connecting..." : "Disconnecting..."
                    color: deviceButton.fg
                    opacity: 0.9
                    font.pixelSize: 14
                }
            }
        }

        background: Rectangle {
            id: background
            radius: 8
            color: {
                if (modelData.state === BluetoothDeviceState.Connecting) {
                    return Theme.blue.darker(2)
                }
                return deviceMenu.visible || deviceButton.hovered ? deviceButton.backgroundColor.lighter(1.4) : deviceButton.backgroundColor
            }

            Behavior on color {
                ColorAnimation {
                    duration: 100
                }
            }
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: deviceMenu.visible = true
        }

        Connections {
            target: GlobalState
            function onPanelVisibleChanged() {
                deviceMenu.visible = false
            }
        }

        PopupWindow {
            id: deviceMenu
            visible: false
            grabFocus: true
            color: "transparent"
            implicitWidth: 120
            implicitHeight: menu.implicitHeight

            anchor {
                item: deviceButton
                rect.x: deviceButton.width - implicitWidth
                rect.y: deviceButton.height
            }

            PopupMenu {
                id: menu
                anchors.fill: parent

                MenuButton {
                    text: "Trusted"
                    symbol: deviceButton.modelData.trusted ? "\u{e834}" : "\u{e835}"
                    onClicked: deviceButton.modelData.trusted = !deviceButton.modelData.trusted
                }

                MenuButton {
                    text: "Forget"
                    symbol: "\u{e872}"
                    foreground: Theme.red
                    hoverForegroundColor: Theme.black
                    hoverColor: Theme.red
                    onClicked: {
                        deviceMenu.visible = false
                        deviceButton.modelData.forget()
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: column
        spacing: 0
        anchors.fill: parent
        anchors.margins: 4
        anchors.centerIn: parent

        property var groupedDevices: {
            const devices = {
                "connected": [],
                "paired": []
            }
            for (let d of Bluetooth.devices?.values) {
                if ([BluetoothDeviceState.Connected, BluetoothDeviceState.Disconnecting].includes(d.state)) {
                    devices.connected.push(d)
                } else if (d.paired) {
                    devices.paired.push(d)
                }
            }
            return devices
        }

        Rectangle {
            radius: 8
            color: Theme.blue
            implicitHeight: columnLayout.implicitHeight

            Layout.fillWidth: true

            ColumnLayout {
                id: columnLayout
                spacing: 0

                anchors.fill: parent

                Repeater {
                    id: connectedDevices
                    model: column.groupedDevices.connected.sort((a, b) => b.battery - a.battery)
                    delegate: DeviceButton {
                        fg: Theme.black
                        backgroundColor: Theme.blue
                    }
                }
            }
        }

        Text {
            text: "Paired devices"
            color: Theme.foreground
            font.pixelSize: 14

            Layout.topMargin: 4
            Layout.leftMargin: 4
        }

        Repeater {
            model: column.groupedDevices.paired
            delegate: DeviceButton {}
        }

        Button {
            text: "Add new device"
            font.pixelSize: 14
            font.family: Theme.font.family + " Medium"
            onClicked: {
                Bluetooth.defaultAdapter.discoverable = true
                Bluetooth.defaultAdapter.discovering = true
                Quickshell.execDetached(["blueman-manager"])
            }

            Layout.fillWidth: true
            Layout.topMargin: 4

            background: Rectangle {
                color: parent.hovered ? Theme.focus : Theme.background
                radius: parent.pressed ? height / 2 : 8

                Behavior on radius {
                    NumberAnimation {
                        duration: 100
                    }
                }
                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }
        }
    }
}
