pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import qs.theme

Rectangle {
    id: container
    implicitHeight: 28
    implicitWidth: workspacesRow.implicitWidth + workspacesRow.anchors.margins * 2
    color: Theme.background
    radius: height / 2
    clip: true
    border.width: 2
    border.color: Theme.focus

    readonly property list<string> kanjiDigits: ["特", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
    readonly property int currentIdx: repeater.model.findIndex(ws => ws.active)

    Rectangle {
        id: highlight
        readonly property var active: repeater.count > 0 && repeater.itemAt(container.currentIdx)
        width: active ? active.width : 0
        height: 20
        radius: height / 2
        color: Theme.focus
        x: active ? active.x + 4 : 0
        y: 4

        Behavior on x {
            NumberAnimation {
                duration: 200
                easing.type: Easing.InOutBack
            }
        }

        Behavior on width {
            NumberAnimation {
                duration: 150
                easing.type: Easing.InCubic
            }
        }
    }

    RowLayout {
        id: workspacesRow
        visible: Hyprland.workspaces?.values.length > 0
        spacing: 0
        anchors {
            fill: parent
            margins: 4
        }

        Repeater {
            id: repeater
            model: [...Hyprland.workspaces.values].filter(
                ws => (ws.active || ws.toplevels.values?.length > 0) && ws.monitor?.name == Screen?.name
            )?.sort((a, b) => a.id - b.id)

            Workspace{

            }
        }
    }

    ClientPreview {
        id: preview
    }

    ClientMenu {
        id: menu
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 150
            easing.type: Easing.InOutQuad
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent({ name }) {
            if (['openwindow', 'closewindow', 'activewindowv2'].includes(name)) {
                Hyprland.refreshToplevels()
                Hyprland.refreshWorkspaces()
            }
        }
    }

    Component.onCompleted: {
        Hyprland.refreshToplevels()
        Hyprland.refreshWorkspaces()
    }
}
