import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

import qs.theme
import qs.utils

PopupWindow {
    id: preview
    property var icon: null
    property var modelData: null

    anchor {
        item: icon
        rect.x: parseInt((icon?.width - info.width) / 2) || 0
        rect.y: parseInt(icon?.height + 4) || 0
    }
    implicitHeight: info.height
    implicitWidth: info.width
    color: "transparent"

    onVisibleChanged: {
        if (visible && modelData?.lastIpcObject?.title) {
            copy.captureSource = ToplevelManager.toplevels.values.find(
                t => t.title == modelData.lastIpcObject?.title
            )
            copy.captureFrame()
        }
    }

    Rectangle {
        id: info
        opacity: Number(parent.visible)
        implicitWidth: column.implicitWidth + 16
        height: column.implicitHeight + 16
        color: Theme.black
        radius: 8
        border {
            color: Theme.focus
            width: 2
        }

        Column {
            id: column
            spacing: 8
            anchors.centerIn: parent

            RowLayout {
                id: row
                spacing: 8

                IconImage {
                    source: IconUtils.getPath(preview.modelData?.lastIpcObject.class)
                    implicitSize: 20
                    asynchronous: true
                }

                Text {
                    id: title
                    text: preview.modelData?.lastIpcObject?.title || ""
                    elide: Text.ElideRight
                    font {
                        pixelSize: 16
                        family: Theme.font.family
                    }
                    color: Theme.foreground

                    Layout.maximumWidth: copy.width - 32
                }
            }

            ScreencopyView {
                id: copy
                visible: hasContent
                width: sourceSize.width / sourceSize.height * 300
                height: 300
            }
        }

        Behavior on opacity {
            OpacityAnimator {
                duration: 150
            }
        }
    }
}
