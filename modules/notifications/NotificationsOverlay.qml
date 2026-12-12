import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland

import qs.state

PanelWindow {
    id: panel
    margins.top: 4
    margins.right: 4
    anchors {
        top: true
        right: true
        bottom: true
    }

    screen: Quickshell.screens.filter(s => s.name == Hyprland.focusedWorkspace?.monitor?.name)[0] || null
    implicitWidth: 360
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay

    property list<Notification> notifications: []

    NotificationServer {
        id: server
        bodyHyperlinksSupported: true
        bodyMarkupSupported: true
        keepOnReload: false
        bodyImagesSupported: true
        imageSupported: true
        actionsSupported: true
        persistenceSupported: true
        actionIconsSupported: true
        inlineReplySupported: true

        onNotification: notification => {
            console.log("ntoast received", notification, notification?.summary);
            if (GlobalState.doNotDisturb)
                return;
            notification.tracked = true;
            // replace existing notifications with the same id
            for (let i = 0; i < panel.notifications.length; i++) {
                const n = panel.notifications[i];
                if (n.id === notification.id) {
                    panel.notifications[i] = notification;
                    return;
                }
            }
            panel.notifications.push(notification);
        }
    }

    mask: Region {
        item: container
    }

    ColumnLayout {
        id: container
        spacing: 8
        z: 10
        Repeater {
            id: notificationList
            model: panel.notifications
            NotificationPopup {
                required property int index
                onDismissed: {
                    panel.notifications.splice(index, 1);
                }
            }
        }
    }

    Connections {
        target: GlobalState
        function onDoNotDisturbChanged() {
            if (GlobalState.doNotDisturb) {
                panel.notifications = [];
            }
        }
    }
}
