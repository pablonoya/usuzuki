pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

import qs.components
import qs.theme
import qs.utils

Item {
    id: root
    property HyprlandToplevel toplevel
    readonly property string address: toplevel?.lastIpcObject.address ?? ""
    property alias popupVisible: popup.visible

    PopupWindow {
        id: popup
        implicitWidth: 320
        implicitHeight: menuContainer.implicitHeight
        color: "transparent"
        grabFocus: true
        anchor {
            item: root.parent
            rect.x: (root.parent.width - implicitWidth) / 2
            rect.y: root.parent.height + 4
            rect.width: implicitWidth
            rect.height: 1
        }

        PopupMenu {
            id: menuContainer
            anchors.fill: parent
            radius: 16
            padding: 20
            itemSpacing: 8

            RowLayout {
                spacing: 8
                Layout.fillWidth: true

                IconImage {
                    source: IconUtils.getPath(root.toplevel?.lastIpcObject.class ?? "")
                    implicitSize: 20
                    asynchronous: true
                }

                Text {
                    text: root.toplevel?.lastIpcObject.title ?? ""
                    color: Theme.foreground
                    font.family: Theme.font.family
                    font.pixelSize: 16
                    elide: Text.ElideRight

                    Layout.fillWidth: true
                }
            }

            Text {
                text: "Actions"
                color: Theme.foreground
                font: Theme.font
            }

            RowLayout {
                spacing: 8

                Repeater {
                    model: [
                        {
                            icon: "\u{f550}",
                            label: "Float",
                            accent: Theme.blue,
                            dispatcher: `hl.dsp.window.float { window='address:${root.address}' }`
                        },
                        {
                            icon: "\u{e5d0}",
                            label: "Maximize",
                            accent: Theme.blue,
                            dispatcher: `hl.dsp.window.fullscreen { mode="maximized", action="toggle", window='address:${root.address}' }`
                        },
                        {
                            icon: "\u{e5cd}",
                            label: "Close",
                            accent: Theme.red,
                            dispatcher: `hl.dsp.window.close { window='address:${root.address}' }`
                        }
                    ]

                    Button {
                        id: button
                        required property var modelData

                        onClicked: {
                            if (!root.address)
                                return
                            Hyprland.dispatch(button.modelData.dispatcher)
                        }

                        contentItem: RowLayout {
                            spacing: 4

                            Text {
                                text: button.modelData.icon
                                color: button.hovered ? Theme.black : Theme.foreground
                                renderType: Text.NativeRendering
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 16
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Text {
                                text: button.modelData.label
                                color: button.hovered ? Theme.black : Theme.foreground
                                font.family: Theme.font.family + " Medium"
                                font.pixelSize: 14
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        background: Rectangle {
                            radius: button.pressed ? height / 2 : 8
                            color: button.hovered ? button.modelData.accent : Theme.focus

                            Behavior on radius {
                                NumberAnimation {
                                    duration: 100
                                }
                            }
                            Behavior on color {
                                ColorAnimation {
                                    duration: 100
                                }
                            }
                        }

                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }
            }

            Repeater {
                model: [...Hyprland.monitors.values].sort((a, b) => a.id - b.id)

                ColumnLayout {
                    id: monitorRow
                    required property int index
                    required property HyprlandMonitor modelData
                    spacing: 8

                    Text {
                        text: Hyprland.monitors.values.length > 1 ? `Workspace in ${monitorRow.modelData.name}` : "Workspace"
                        color: Theme.foreground
                        font: Theme.font
                    }

                    RowLayout {
                        spacing: 4

                        Repeater {
                            model: 7

                            Button {
                                id: workspaceBtn
                                required property int index
                                readonly property int workspace: monitorRow.index * 7 + index + 1
                                readonly property bool current: root.toplevel?.workspace?.id === workspace
                                padding: 4

                                Layout.fillWidth: true

                                onClicked: {
                                    if (!root.address)
                                        return
                                    Hyprland.dispatch(`hl.dsp.window.move { workspace = ${workspaceBtn.workspace}, window = 'address:${root.address}' }`)
                                }

                                contentItem: Text {
                                    text: workspaceBtn.index + 1
                                    color: workspaceBtn.current ? Theme.black : Theme.foreground
                                    font.family: Theme.font.family + " Medium"
                                    font.pixelSize: 14
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                background: Rectangle {
                                    radius: workspaceBtn.current || workspaceBtn.pressed ? height / 2 : 8
                                    color: workspaceBtn.current ? Theme.accent : workspaceBtn.hovered ? Theme.focus : Theme.background

                                    Behavior on radius {
                                        NumberAnimation {
                                            duration: 100
                                        }
                                    }

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 100
                                        }
                                    }
                                }

                                HoverHandler {
                                    cursorShape: Qt.PointingHandCursor
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
