pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets

import qs.theme
import qs.state
import qs.utils
import qs.components

WrapperRectangle {
    id: audioSliders
    margin: 8
    color: Theme.black
    radius: 16

    Connections {
        target: GlobalState
        function onPanelVisibleChanged() {
            if (!GlobalState.panelVisible) {
                sinkControl.closeSelector()
                sourceControl.closeSelector()
            }
        }
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource, Pipewire.nodes]
    }

    component AudioControl: ColumnLayout {
        id: root
        spacing: 4
        property PwNode node
        property bool isSink
        property string label
        property color accentColor
        property string textIcon

        readonly property var options: Pipewire.nodes.values.filter(n => n.isSink == root.isSink && PwNodeType.toString(n.type).includes('Audio') && n.description)
        readonly property bool switchable: options.length > 1

        signal selectorToggled

        function closeSelector() {
            deviceMenu.visible = false
        }

        function slideVolume(angleDelta: real) {
            const volume = node.audio.volume + Math.sign(angleDelta) * 0.05
            node.audio.volume = Math.min(1, Math.max(0, volume))
        }

        RowLayout {
            Text {
                text: root.label
                color: Theme.foreground
                font: Theme.font

                Layout.fillWidth: true
            }

            Rectangle {
                id: pillItem
                implicitWidth: Math.min(180, deviceName.implicitWidth + 12)
                implicitHeight: deviceName.implicitHeight
                radius: height / 2
                color: Theme.black
                border.width: 1
                border.color: deviceMenu.visible ? root.accentColor.darker(1.5) : (pillMouse.containsMouse ? root.accentColor : Theme.black)

                Text {
                    id: deviceName
                    anchors {
                        fill: parent
                        leftMargin: 6
                        rightMargin: 6
                    }

                    text: root.node?.description ?? ""
                    font: Theme.font
                    color: root.accentColor
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: pillMouse
                    anchors.fill: parent
                    enabled: root.switchable
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        deviceMenu.visible = !deviceMenu.visible
                        root.selectorToggled()
                    }
                }
            }
        }

        PopupWindow {
            id: deviceMenu
            visible: false
            grabFocus: true
            color: "transparent"

            implicitWidth: Math.max(pillItem.width, 200)
            implicitHeight: menu.implicitHeight

            anchor {
                item: pillItem
                rect.x: Math.round(pillItem.width - implicitWidth)
                rect.y: 0
            }

            PopupMenu {
                id: menu
                anchors.fill: parent
                radius: 12
                padding: 12
                border.color: root.accentColor.darker(1.5)

                Repeater {
                    model: root.options

                    delegate: Rectangle {
                        id: option
                        required property PwNode modelData

                        readonly property bool current: modelData.id === root.node?.id

                        width: parent.width
                        implicitHeight: 28
                        radius: 8
                        color: optionMouse.containsMouse ? root.accentColor : "transparent"

                        Text {
                            text: option.modelData.description
                            color: optionMouse.containsMouse ? Theme.black : (option.current ? root.accentColor : Theme.foreground)
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                            font.family: Theme.font.family + " Medium"
                            font.pixelSize: Theme.font.pixelSize

                            anchors {
                                left: parent.left
                                leftMargin: 8
                                right: parent.right
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: optionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (option.modelData.isSink)
                                    Pipewire.preferredDefaultAudioSink = option.modelData
                                else
                                    Pipewire.preferredDefaultAudioSource = option.modelData
                                deviceMenu.visible = false
                            }
                        }
                    }
                }
            }
        }

        RowLayout {
            spacing: 12

            MaterialIconButton {
                padding: 2
                text: root.textIcon
                filled: 1
                pixelSize: 18
                backgroundColor: root.node?.audio.muted ? Theme.focus : Theme.black
                hoverColor: root.node?.audio.muted ? root.accentColor.darker(1.5) : Theme.focus
                onClicked: root.node.audio.muted = !root.node?.audio.muted
            }

            FlatSlider {
                implicitWidth: 200
                bg: root.node?.audio.muted ? Theme.focus : root.accentColor
                value: Math.round(root.node?.audio.volume * 100)
                onMoved: root.node.audio.volume = value / 100
                onWheel: event => root.slideVolume(event.angleDelta.y)
            }

            Text {
                text: Math.round(root.node?.audio.volume * 100) + "%"
                color: Theme.foreground
                font: Theme.font
                horizontalAlignment: Text.AlignRight

                Layout.preferredWidth: 28
            }
        }
    }

    ColumnLayout {
        spacing: 12
        visible: Boolean(Pipewire.defaultAudioSource && Pipewire.defaultAudioSink)

        AudioControl {
            id: sinkControl
            label: "Volume"
            node: Pipewire.defaultAudioSink
            isSink: true
            accentColor: Theme.blue
            textIcon: IconUtils.volumeIcon(this.node?.audio.volume * 100, this.node?.audio.muted)
            onSelectorToggled: sourceControl.closeSelector()
        }

        AudioControl {
            id: sourceControl
            label: "Microphone"
            node: Pipewire.defaultAudioSource
            isSink: false
            accentColor: Theme.green
            textIcon: node?.audio.muted ? "\u{e02b}" : "\u{e029}"
            onSelectorToggled: sinkControl.closeSelector()
        }
    }
}
