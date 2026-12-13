import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls

import qs.modules.sidepanel.calendar
import qs.modules.sidepanel.control_center
import qs.modules.sidepanel.media_panel
import qs.modules.sidepanel.notification_center

import qs.state

PanelWindow {
    id: sidepanel
    implicitWidth: 324
    color: "transparent"
    exclusiveZone: 0
    margins.top: 4
    anchors {
        top: true
        bottom: true
        right: true
    }

    property bool open: GlobalState.panelVisible

    onOpenChanged: {
        if (sidepanel.open) {
            const focusedScreen = Quickshell.screens.filter(s => s.name == Hyprland.focusedWorkspace?.monitor?.name)[0]
            if (focusedScreen && sidepanel.screen != focusedScreen) {
                sidepanel.screen = focusedScreen
            }
        }
    }

    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: stack
        spacing: 8

        Calendar {
            id: calendar
        }
        ControlCenter {
            id: controlCenter
        }
        MediaPanel {
            id: mediaPanel
        }
        NotificationCenter {
            id: notificationCenter
        }
    }

    mask: Region {
        regions: [
            Region {
                item: calendar
            },
            Region {
                item: controlCenter
            },
            Region {
                item: mediaPanel
            },
            Region {
                item: notificationCenter
            }
        ]
    }
}
