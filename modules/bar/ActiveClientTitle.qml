import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Widgets

import qs.theme
import qs.utils

WrapperRectangle {
    id: root
    visible: root.activatedClient
    leftMargin: 8
    rightMargin: 8
    implicitHeight: 28
    radius: height / 2
    color: Theme.background
    clip: true
    border.width: 2
    border.color: Theme.focus

    property HyprlandToplevel activatedClient: Hyprland.focusedWorkspace?.toplevels?.values.filter(
        t => t.activated
    )[0] || null

    RowLayout {
        id: row
        spacing: 8

        IconImage {
            id: iconItem
            source: IconUtils.getPath(root.activatedClient?.lastIpcObject.class)
            implicitSize: 20
        }

        Text {
            id: label
            text: root.activatedClient?.title || ""
            color: Theme.foreground
            elide: Text.ElideRight
            font.family: Theme.font.family
            font.pixelSize: 14

            Layout.fillWidth: true
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 100
            easing: Easing.InOutExpo
        }
    }
}
