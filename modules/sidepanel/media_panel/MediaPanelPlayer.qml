import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts

import qs.services
import qs.state
import qs.theme
import qs.utils
import qs.components

RowLayout {
    id: media
    property MprisPlayer player
    property color background: Theme.background
    property color foreground: Theme.foreground
    spacing: 16

    Behavior on foreground {
        ColorAnimation {
            duration: 100
        }
    }

    Loader {
        active: media.player !== null
        Layout.fillWidth: true
        Layout.fillHeight: true

        sourceComponent: Component {
            RowLayout {
                spacing: 16

                ColumnLayout {
                    spacing: 4

                    ScrollingText {
                        running: GlobalState.panelVisible
                        text: media.player.trackTitle
                        foreground: media.foreground
                        background: media.background
                        font.family: Theme.font.family + " Medium"

                        Layout.minimumHeight: 22
                        Layout.fillWidth: true
                    }

                    Text {
                        text: media.player.trackArtist + (media.player.trackAlbum && ` · ${media.player.trackAlbum}`)
                        color: media.foreground
                        font: Theme.font
                        elide: Text.ElideRight

                        Layout.minimumHeight: 21
                        Layout.fillWidth: true
                    }

                    WaveProgressBar {
                        id: waveBar
                        fg: media.foreground
                        bg: media.background
                        from: 0
                        to: media.player.length
                        value: media.player.position
                        playing: media.player.isPlaying

                        onSeeked: v => {
                            media.player.position = Math.max(0, Math.min(v, media.player.length))
                        }

                        Layout.fillWidth: true
                    }

                    RowLayout {
                        spacing: 1

                        MediaControls {
                            player: media.player
                            foreground: media.foreground
                            background: media.background
                            playPixelSize: 24
                        }

                        Text {
                            function formatTime(totalSeconds: real): string {
                                const hours = Math.floor(totalSeconds / 3600)
                                const minutes = Math.floor((totalSeconds % 3600) / 60)
                                const seconds = Math.floor(totalSeconds % 60)

                                const mins = String(minutes).padStart(2, '0')
                                const secs = String(seconds).padStart(2, '0')

                                return hours > 0 ? `${hours}:${mins}:${secs}` : `${mins}:${secs}`
                            }

                            text: `${formatTime(media.player.position)} / ${formatTime(media.player.length)}`
                            color: media.foreground
                            font: Theme.font
                            horizontalAlignment: Text.AlignRight

                            Layout.fillWidth: true
                        }
                    }

                    Timer {
                        running: media.player.playbackState == MprisPlaybackState.Playing
                        interval: 1000
                        repeat: true
                        onTriggered: media.player.positionChanged()
                    }
                }

                Item {
                    Layout.preferredWidth: 88
                    Layout.preferredHeight: 88

                    RoundedImage {
                        id: cover
                        source: media.player.trackArtUrl
                        size: 88
                        radius: 8

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: 26
                        height: 26
                        color: media.background
                        radius: width
                        clip: true

                        x: -8
                        y: cover.y + cover.height - 16

                        RoundedImage {
                            id: playerIcon
                            anchors.centerIn: parent
                            source: IconUtils.getPath(media.player?.desktopEntry)
                            size: 24
                            radius: 12
                        }
                    }

                    MouseArea {
                        enabled: media.player.canRaise
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: media.player.raise()
                    }
                }
            }
        }
    }

    Connections {
        target: DominantcolorsService
        function onPlayerColorsChanged() {
            if (!media.player)
                return
            const entry = DominantcolorsService.playerColors[media.player.dbusName]

            if (entry) {
                media.background = entry.bg
                media.foreground = entry.fg
            }
        }
    }
}
