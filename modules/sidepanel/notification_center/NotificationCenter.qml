pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

import qs.state
import qs.theme
import qs.components

WrapperRectangle {
    id: root
    implicitWidth: 320
    topMargin: 8
    leftMargin: 8
    color: Theme.black
    radius: 16
    clip: true
    border.color: Theme.focus
    border.width: 2
    x: GlobalState.panelVisible ? 0 : width + 4

    // calculate available screen height
    implicitHeight: Math.min(column.implicitHeight + 20, Screen.height - root.y - 48)

    readonly property real clearStaggerDelay: 44

    Behavior on x {
        NumberAnimation {
            duration: 300
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 50
            easing.type: Easing.InOutBounce
        }
    }

    ListModel {
        id: notificationModel
    }

    function formatTime(time) {
        const difference = new Date() - time
        if (difference < 60000)
            return Math.floor(difference / 1000) + "s"
        if (difference < 3600000)
            return Math.floor(difference / 60000) + "m"
        return Math.floor(difference / 3600000) + "h"
    }

    function notificationIndex(id) {
        for (let i = 0; i < notificationModel.count; i++) {
            if (notificationModel.get(i).id === id)
                return i
        }
        return -1
    }

    function refreshNotification(notification) {
        const i = notificationIndex(notification.id)
        if (i === -1)
            return
        notificationModel.setProperty(i, "summary", notification.summary)
        notificationModel.setProperty(i, "body", notification.body)
        notificationModel.setProperty(i, "appName", notification.appName)
        notificationModel.setProperty(i, "appIcon", notification.appIcon)
        if (notification.image)
            notificationModel.setProperty(i, "image", notification.image)
    }

    // Closed notifications are destroyed along with their image unless retained.
    property var retained: ({})

    function removeNotification(id) {
        const i = notificationIndex(id)
        if (i !== -1)
            notificationModel.remove(i)

        // forget it first: dismiss() emits closed, which calls back in here
        const lock = retained[id]
        delete retained[id]
        if (lock?.object.tracked)
            lock.object.dismiss()
        lock?.destroy()
    }

    Component {
        id: retainer
        RetainableLock {
            locked: true
        }
    }

    function clearAll() {
        if (notificationRepeater.count === 0)
            return
        for (let i = 0; i < notificationRepeater.count; i++) {
            const card = notificationRepeater.itemAt(i)
            card.dismissDelay = i * clearStaggerDelay
            card.dismiss()
        }
    }

    Timer {
        id: notificationTimer
        running: GlobalState.panelVisible
        interval: 1000
        repeat: GlobalState.panelVisible && notificationModel.count > 0
        onTriggered: {
            for (let i = 0; i < notificationModel.count; i++) {
                notificationModel.setProperty(i, "elapsedTime", root.formatTime(notificationModel.get(i).time))
            }
        }
    }

    NotificationServer {
        id: server
        keepOnReload: false
        bodyHyperlinksSupported: true
        bodyMarkupSupported: true
        bodyImagesSupported: true
        imageSupported: true
        actionsSupported: true
        persistenceSupported: true
        actionIconsSupported: true
        inlineReplySupported: true

        onNotification: notification => {
            if (notification.transient)
                return
            notification.tracked = true
            notification.time = new Date()
            notification.elapsedTime = "now"
            notificationModel.insert(0, notification)

            for (const signal of ["summaryChanged", "bodyChanged", "appNameChanged", "appIconChanged", "imageChanged"])
                notification[signal].connect(() => root.refreshNotification(notification))
            const id = notification.id
            // clicked away on the popup; timeouts and app-side closes stay in the history
            notification.closed.connect(reason => {
                if (reason === NotificationCloseReason.Dismissed)
                    root.removeNotification(id)
            })
            root.retained[id] = retainer.createObject(root, {
                object: notification
            })
        }
    }

    ColumnLayout {
        id: column

        RowLayout {
            spacing: 4

            Layout.rightMargin: 8

            Text {
                text: `Notifications ${notificationModel.count ? ` (${notificationModel.count})` : ""}`
                font.family: Theme.font.family + " Medium"
                font.pixelSize: Theme.font.pixelSize
                color: Theme.foreground

                Layout.fillWidth: true
            }

            MaterialIconButton {
                padding: 2
                text: GlobalState.doNotDisturb ? "\u{e7f6}" : "\u{e7f4}"
                foreground: GlobalState.doNotDisturb ? Theme.background : Theme.foreground
                backgroundColor: GlobalState.doNotDisturb ? Theme.magenta : Theme.black
                hoverColor: Theme.magenta.darker(1.4)
                onClicked: GlobalState.doNotDisturb = !GlobalState.doNotDisturb
            }

            MaterialIconButton {
                padding: 2
                text: "\u{e0b8}"
                foreground: Theme.foreground
                backgroundColor: Theme.black
                hoverColor: Theme.red.darker(1.4)
                onClicked: root.clearAll()
            }
        }

        Item {
            implicitHeight: scroll.implicitHeight

            Layout.fillWidth: true
            Layout.fillHeight: true

            ScrollView {
                id: scroll
                anchors.fill: parent
                anchors.bottomMargin: 8
                clip: true

                property bool hasOverflow: ScrollBar.vertical.size < 1.0
                property real scrollPosition: ScrollBar.vertical.position
                property real scrollSize: ScrollBar.vertical.size

                ColumnLayout {
                    spacing: 4

                    Text {
                        visible: notificationModel.count == 0
                        opacity: 0.7
                        text: "No notifications."
                        font.family: Theme.font.family + " Medium"
                        font.pixelSize: 15
                        color: Theme.foreground
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter

                        Layout.preferredWidth: 308
                        Layout.preferredHeight: 32
                    }

                    Repeater {
                        id: notificationRepeater
                        model: notificationModel
                        NotificationCard {
                            required property int index
                            onDismissed: {
                                root.removeNotification(notificationModel.get(index).id)
                            }
                        }
                    }
                }
            }

            Rectangle {
                z: 10
                height: 20
                visible: scroll.hasOverflow && scroll.scrollPosition > 0

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }

                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop {
                        position: 0.0
                        color: root.color
                    }
                    GradientStop {
                        position: 1.0
                        color: "transparent"
                    }
                }
            }

            Rectangle {
                z: 10
                height: 20
                bottomLeftRadius: 4
                bottomRightRadius: 4
                visible: scroll.hasOverflow && scroll.scrollPosition < 1 - scroll.scrollSize

                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 8
                }

                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop {
                        position: 0.0
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1.0
                        color: root.color
                    }
                }
            }
        }
    }
}
