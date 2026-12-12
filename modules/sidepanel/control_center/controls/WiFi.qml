import QtQuick
import QtQuick.Layouts
import Quickshell.Networking

import qs.theme


RowLayout {
    id: wifi

    property color foreground: {
        if (WiFiService.state === ConnectionState.Connected)
            return Theme.blue.darker(3);
        return Networking.wifiEnabled ? Theme.cyan.darker(3) : Theme.foreground;
    }

    property color background: {
        if (WiFiService.state === ConnectionState.Connected)
            return Theme.blue;
        return Networking.wifiEnabled ? Theme.cyan : Theme.focus;
    }

    property real compoundRadius: {
        if (WiFiService.state === ConnectionState.Connected)
            return 12;
        return Networking.wifiEnabled ? 16 : 20;
    }

    FlatButton {
        iconText: "\u{e63e}"
        text: WiFiService.name
        fg: wifi.foreground
        bg: wifi.background
        radius: wifi.compoundRadius
        onClicked: WiFiService.toggle()
    }
}
