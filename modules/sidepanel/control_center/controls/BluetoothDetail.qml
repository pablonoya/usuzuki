import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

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

    ColumnLayout {
        id: column
        spacing: 0
        anchors.fill: parent
        anchors.margins: 4
        anchors.centerIn: parent

        property var groupedDevices: {
            const devices = { "connected": [], "paired": [] }
            for (let d of Bluetooth.devices?.values) {
                if ([BluetoothDeviceState.Connected, BluetoothDeviceState.Disconnecting].includes(d.state)) {
                    devices.connected.push(d);
                } else if ([BluetoothDeviceState.Disconnected, BluetoothDeviceState.Connecting].includes(d.state)) {
                    devices.paired.push(d);
                }
            }
            return devices;
        }

        component DeviceButton: Button {
            id: deviceButton
            leftPadding: 8
            rightPadding: 8
            onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()

            property color fg: Theme.foreground
            property alias bg: background.color
            required property var modelData

            Layout.fillWidth: true

            contentItem: RowLayout {
                spacing: 8

                Image {
                    source: Quickshell.iconPath(modelData.icon)
                    sourceSize {
                        width: 15
                        height: 15
                    }
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        colorization: 1
                        colorizationColor: deviceButton.fg
                    }

                    Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                    spacing: 0

                    RowLayout {
                        Text {
                            text: modelData.name
                            color: deviceButton.fg
                            font.family: Theme.font.family + " Medium"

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

            background: Rectangle{
                id: background
                opacity: 0.25
                radius: 8
                color: {
                    if (modelData.state === BluetoothDeviceState.Connecting)
                        return Theme.blue
                    return hovered ? Theme.foreground : "transparent"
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
                    model: column.groupedDevices.connected?.sort(
                        (a, b) => b.battery - a.battery
                    )
                    delegate: DeviceButton {
                        fg: Theme.black
                    }
                }
            }
        }

        Text {
            text: "Devices"
            color: Theme.foreground
            font.pixelSize: 14

            Layout.topMargin: 4
            Layout.leftMargin: 4
        }

        Repeater {
            model: column.groupedDevices["paired"]
            delegate: DeviceButton {}
        }
    }
}
