import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.theme
import qs.components

WrapperRectangle {
    id: root
    implicitWidth: 300
    color: Theme.black
    margin: 8
    radius: 8
    border.color: Theme.focus
    border.width: 1

    required property var modelData
    property real dismissDelay: 0
    signal dismissed

    function dismiss() {
        dismissAnimation.restart()
    }

    RowLayout {
        id: row
        spacing: 12

        NotificationIcon {
            modelData: root.modelData
            Layout.alignment: Qt.AlignTop
        }

        ColumnLayout {
            RowLayout {
                spacing: 4
                Layout.preferredHeight: 20

                ScrollingText {
                    text: `${root.modelData.summary} <font size='2'>· ${root.modelData.appName}</font>`
                    foreground: Theme.foreground
                    background: Theme.black
                    font.family: Theme.font.family + " Medium"
                    font.pixelSize: Theme.font.pixelSize

                    Layout.fillWidth: true
                }

                Item {
                    height: 20
                    width: Math.max(elapsedTime.width, dismissButton.width)

                    Text {
                        id: elapsedTime
                        anchors {
                            right: parent.right
                            bottom: parent.bottom
                            bottomMargin: 1
                        }
                        text: root.modelData.elapsedTime
                        font.family: Theme.font.family + " Medium"
                        font.pixelSize: 12
                        color: Theme.foreground
                    }

                    MaterialIconButton {
                        id: dismissButton
                        anchors.right: parent.right
                        visible: false
                        padding: 0
                        text: "\u{e5cd}"
                        foreground: Theme.foreground
                        hoverForegroundColor: Theme.black
                        backgroundColor: Theme.focus
                        hoverColor: Theme.red
                        onClicked: root.dismiss()
                    }
                }
            }

            Text {
                id: body
                text: root.modelData.body
                font: Theme.font
                color: Theme.foreground
                wrapMode: Text.Wrap

                Layout.fillWidth: true
            }

            NotificationActionRow {
                actions: root.modelData.actions
            }
        }

        HoverHandler {
            onHoveredChanged: {
                dismissButton.visible = hovered
                elapsedTime.visible = !hovered
            }
        }
    }

    SequentialAnimation {
        id: dismissAnimation
        running: false

        PauseAnimation {
            duration: root.dismissDelay
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "x"
                from: 0
                to: root.width + 12
                duration: 150
            }

            NumberAnimation {
                target: root
                property: "opacity"
                from: 1
                to: 0
                duration: 100
            }
        }

        onFinished: root.dismissed()
    }

    Behavior on y {
        NumberAnimation {
            duration: 100
        }
    }
}
