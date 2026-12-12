import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

import qs.theme

RowLayout {
    id: root
    spacing: 1

    property MprisPlayer player
    property color foreground: Theme.foreground
    property color background: Theme.background
    property real playPixelSize: 20
    property bool hideUnavailable: false

    MaterialIconButton {
        id: previous
        focusPolicy: Qt.NoFocus
        padding: 0
        filled: 1
        text: "\u{e045}"
        enabled: root.player?.canGoPrevious ?? false
        visible: !root.hideUnavailable || enabled
        opacity: enabled ? 1 : 0.4
        foreground: root.foreground
        background: Rectangle {
            color: previous.hovered ? root.foreground : root.background
            opacity: 0.25
            radius: width / 2
        }
        onClicked: root.player.previous()
    }

    MaterialIconButton {
        id: playPause
        focusPolicy: Qt.NoFocus
        padding: 0
        pixelSize: root.playPixelSize
        text: root.player?.isPlaying ? "\u{e1a2}" : "\u{e1c4}"
        enabled: root.player?.canTogglePlaying ?? false
        foreground: root.foreground
        background: Rectangle {
            color: playPause.hovered ? root.foreground : root.background
            opacity: 0.25
            radius: width / 2
        }
        onClicked: root.player.togglePlaying()
    }

    MaterialIconButton {
        id: next
        focusPolicy: Qt.NoFocus
        padding: 0
        filled: 1
        text: "\u{e044}"
        enabled: root.player?.canGoNext ?? false
        visible: !root.hideUnavailable || enabled
        opacity: enabled ? 1 : 0.4
        foreground: root.foreground
        background: Rectangle {
            color: next.hovered ? root.foreground : root.background
            opacity: 0.25
            radius: width / 2
        }
        onClicked: root.player.next()
    }
}
