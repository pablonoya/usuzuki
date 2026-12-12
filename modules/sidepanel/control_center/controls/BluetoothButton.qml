import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

import qs.theme

RowLayout {
    id: bluetooth
    spacing: 2

    property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    property bool active: adapter?.enabled || false
    property var connectedDevices: adapter?.devices.values.filter(device => device.connected)?.map(d => d.name).join(", ")
    property bool menuOpened: false

    property color foreground: {
        if (adapter?.state == BluetoothAdapterState.Blocked || adapter?.state == BluetoothAdapterState.Disabled)
            return Theme.foreground;
        if (connectedDevices?.length > 0)
            return Theme.blue.darker(3);
        return Theme.cyan.darker(3);
    }

    property color background: {
        if (adapter?.state == BluetoothAdapterState.Disabled || adapter?.state == BluetoothAdapterState.Blocked)
            return Theme.focus;
        if (connectedDevices?.length > 0)
            return Theme.blue;
        return Theme.cyan;
    }

    FlatButton {
        text: bluetooth.menuOpened || !bluetooth.connectedDevices ? "Bluetooth" : bluetooth.connectedDevices
        topLeftRadius: bluetooth.active ? 12 : 20
        bottomLeftRadius: bluetooth.active ? 12 : 20
        topRightRadius: bluetooth.active ? 4 : 8
        bottomRightRadius: bluetooth.active ? 4 : 8

        iconText: bluetooth.connectedDevices?.length > 0 ? "\u{e1a8}" : "\u{e1a7}"
        fg: bluetooth.foreground
        bg: bluetooth.background

        radius: bluetooth.active ? 8 : 20

        onClicked: adapter.enabled = !adapter.enabled
    }

    DropdownButton {
        opened: bluetooth.menuOpened
        fg: bluetooth.foreground
        bg: bluetooth.background
        topLeftRadius: bluetooth.active ? 4 : 8
        bottomLeftRadius: bluetooth.active ? 4 : 8
        topRightRadius: bluetooth.active ? 12 : 20
        bottomRightRadius: bluetooth.active ? 12 : 20
        onClicked: bluetooth.menuOpened = !bluetooth.menuOpened
    }
}
