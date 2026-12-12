import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import qs.theme

Item {
    id: workspace
    implicitWidth: row.implicitWidth + 16

    required property int index
    required property HyprlandWorkspace modelData

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: container.kanjiDigits[(workspace.modelData?.id - 1) % 7 + 1]
            color: Theme.foreground
            font.family: Theme.font.family + " Medium"
        }

        RowLayout {
            visible: workspace.modelData.toplevels.values.length > 0
            spacing: 8

            Repeater {
                model: [...workspace.modelData.toplevels.values].sort(
                    (a, b) => (a.lastIpcObject?.at?.[0] ?? 0) - (b.lastIpcObject?.at?.[0] ?? 0)
                )
                ClientIcon {
                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.AllButtons
                        propagateComposedEvents: true
                        hoverEnabled: true
                        onHoveredChanged: {
                            preview.icon = parent
                            preview.modelData = parent.modelData
                            preview.visible = mouseArea.containsMouse
                        }
                        onClicked: mouse => {
                            mouse.accepted = false
                            const address = modelData.lastIpcObject.address
                            if (mouse.button == Qt.LeftButton) {
                                Hyprland.dispatch(
                                    `hl.dsp.focus { window = 'address:${address}' }`
                                )
                            } else if (mouse.button == Qt.MiddleButton) {
                                Hyprland.dispatch(
                                    `hl.dsp.window.close { window = 'address:${address}'}`
                                )
                            } else if (mouse.button == Qt.RightButton) {
                                if (preview.visible)
                                    preview.visible = false
                                menu.toplevel = parent.modelData
                                menu.popupVisible = !menu.popupVisible
                            }
                        }
                    }
                }
            }
        }
    }
}
