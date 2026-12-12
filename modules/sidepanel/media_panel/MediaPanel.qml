pragma ComponentBehavior: Bound

import Quickshell.Services.Mpris
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.services
import qs.state
import qs.theme
import qs.utils

WrapperRectangle {
    id: mediaDock
    visible: Mpris.players?.values.length > 0
    x: GlobalState.panelVisible ? 0 : width + 4
    topMargin: 4
    bottomMargin: 4
    leftMargin: 12
    rightMargin: 12
    width: parent.width
    color: Theme.black
    radius: 16
    border.color: Theme.focus
    border.width: 2

    Behavior on x {
        NumberAnimation {
            duration: 250
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on color {
        ColorAnimation {
            duration: 100
            easing.type: Easing.InCubic
        }
    }

    RowLayout {
        id: mediaStack
        spacing: 0

        MediaPanelPlayer {
            id: popup
            visible: Mpris.players.values.length > 0
            player: Mpris.players.values[tabs.currentIndex] ?? null
            onBackgroundChanged: mediaDock.color = background
            onForegroundChanged: mediaDock.border.color = foreground
        }

        TabBar {
            id: tabs
            visible: Mpris.players.values.length > 1
            rotation: 90

            Layout.leftMargin: -12
            Layout.rightMargin: -width / 2

            Repeater {
                model: Mpris.players
                TabButton {
                    required property real index
                    required property var modelData
                    padding: 0
                    opacity: index == tabs.currentIndex ? 1 : 0.6
                    icon {
                        source: IconUtils.getPath(modelData.desktopEntry)
                        width: 17
                        height: 17
                    }
                    background: Rectangle {
                        color: "transparent"
                    }
                }
            }

            background: Rectangle {
                color: "transparent"
            }

            onCurrentIndexChanged: {
                const entry = DominantcolorsService.playerColors[Mpris.players.values[tabs.currentIndex]?.dbusName]
                if (entry) {
                    popup.background = entry.bg
                    popup.foreground = entry.fg
                } else {
                    popup.background = Theme.black
                    popup.foreground = Theme.foreground
                }
            }
        }
    }
}
