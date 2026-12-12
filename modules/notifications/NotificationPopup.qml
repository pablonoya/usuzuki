pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications

import qs.theme
import qs.components

Rectangle {
    id: root
    width: 360
    height: container.implicitHeight + container.anchors.margins * 2
    radius: 12
    color: Theme.black
    border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.red : Theme.focus
    border.width: 2
    z: 10

    required property var modelData
    signal dismissed

    // declared before the content so action buttons sit on top of it
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        propagateComposedEvents: true
        cursorShape: Qt.PointingHandCursor

        onClicked: mouse => {
            if (mouse.button == Qt.LeftButton) {
                const notification = root.modelData
                const action = notification.actions[0]
                action?.invoke()
                // invoke() already dismisses non-resident notifications
                if (!action || notification.resident)
                    notification.dismiss()
                root.dismissed()
            } else if (mouse.button == Qt.RightButton) {
                root.modelData.dismiss()
                root.dismissed()
            }
        }
    }

    RowLayout {
        id: container
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        NotificationIcon {
            modelData: root.modelData
            Layout.alignment: Qt.AlignTop
        }

        ColumnLayout {
            Text {
                id: appName
                text: `${root.modelData.appName}<font size='2'> · ${Qt.formatTime(new Date(), 'hh:mm')}</font>`
                font.family: Theme.font.family
                font.pixelSize: 12
                color: Theme.foreground
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                id: title
                text: root.modelData.summary
                font.family: Theme.font.family + " Medium"
                font.pixelSize: Theme.font.pixelSize
                color: Theme.foreground
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                id: body
                visible: Boolean(root.modelData.body)
                text: root.modelData.body
                textFormat: Text.RichText
                font: Theme.font
                color: Theme.foreground
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            NotificationActionRow {
                actions: root.modelData.actions
                minActions: 1
                onInvoked: {
                    if (root.modelData.resident)
                        root.modelData.dismiss()
                    root.dismissed()
                }
            }

            Rectangle {
                visible: root.modelData.hasInlineReply
                color: Theme.background
                border.color: Theme.focus
                border.width: 1
                height: 20
                radius: height / 2
                Layout.fillWidth: true

                Text {
                    anchors.centerIn: parent
                    text: root.modelData.inlineReplyPlaceholder + "…"
                    color: Theme.foreground
                    font.family: Theme.font.family
                }
            }
        }
    }

    SequentialAnimation {
        id: animation
        running: true
        ParallelAnimation {
            NumberAnimation {
                from: 0
                to: 1
                duration: 100
                target: root
                property: "opacity"
            }
            NumberAnimation {
                from: root.width
                to: 0
                duration: 150
                target: root
                property: "x"
            }
        }
        PauseAnimation {
            duration: 5000
        }
        ParallelAnimation {
            id: exitAnimation
            NumberAnimation {
                to: 0
                duration: 200
                target: root
                property: "opacity"
            }
            NumberAnimation {
                to: root.width
                duration: 150
                target: root
                property: "x"
            }
        }
        onFinished: root.dismissed()
    }
}
