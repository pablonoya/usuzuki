pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Mpris

import qs.components
import qs.services
import qs.theme
import qs.utils

Loader {
    active: Mpris.players?.values.filter(p => p.trackTitle).length > 0
    asynchronous: true
    sourceComponent: Component {
        Rectangle {
            id: mediabar
            visible: player.canPlay
            implicitWidth: row.implicitWidth + 8
            implicitHeight: 28
            radius: player.isPlaying ? height / 2 : 8
            color: mediabar.background
            border.width: 2
            border.color: mediabar.foreground
            property MprisPlayer player
            property color background: Theme.background
            property color foreground: Theme.foreground

            RowLayout {
                id: row
                spacing: 4

                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    rightMargin: 4
                }

                Image {
                    cache: true
                    asynchronous: true
                    source: mediabar.player.trackArtUrl
                    sourceSize.height: 23

                    Layout.leftMargin: 8

                    MouseArea {
                        anchors.fill: parent
                        enabled: mediabar.player.canRaise
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mediabar.player.raise()
                    }
                }

                MarqueeText {
                    Layout.fillWidth: true
                    Layout.minimumHeight: 24
                    Layout.maximumWidth: 200

                    text: `${mediabar.player.trackTitle} · ${mediabar.player.trackArtist}`
                    foreground: mediabar.foreground
                    background: mediabar.background
                    font.pixelSize: 14
                }

                MediaControls {
                    player: mediabar.player
                    foreground: mediabar.foreground
                    background: mediabar.background
                    hideUnavailable: true
                }

                TabBar {
                    id: tabs
                    visible: Mpris.players.values.length > 1

                    Layout.alignment: Qt.AlignRight

                    Repeater {
                        model: Mpris.players

                        TabButton {
                            required property real index
                            required property var modelData
                            opacity: index == tabs.currentIndex ? 1 : 0.5
                            topPadding: 4
                            bottomPadding: 4
                            leftPadding: 4
                            rightPadding: 4

                            icon {
                                source: IconUtils.getPath(modelData.desktopEntry)
                                width: 20
                                height: 20
                            }

                            background: Rectangle {
                                color: "transparent"
                            }
                        }
                    }

                    onCurrentIndexChanged: {
                        const currentPlayer = Mpris.players.values[tabs.currentIndex]

                        if (!currentPlayer && Mpris.players.values.length > 0)
                            currentPlayer = Mpris.players.values.length[0]

                        mediabar.player = currentPlayer
                        console.info('mediabar idx changed', currentPlayer.dbusName)

                        const entry = DominantcolorsService.playerColors[currentPlayer?.dbusName]
                        if (entry) {
                            mediabar.background = entry.bg
                            mediabar.foreground = entry.fg
                        } else {
                            mediabar.background = Theme.background
                            mediabar.foreground = Theme.foreground
                        }
                    }
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 100
                    easing.type: Easing.Linear
                }
            }

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.InOutBack
                }
            }

            Behavior on radius {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.Linear
                }
            }

            Connections {
                target: DominantcolorsService
                function onPlayerColorsChanged() {
                    const entry = DominantcolorsService.playerColors[mediabar.player.dbusName]
                    if (entry) {
                        mediabar.background = entry.bg
                        mediabar.foreground = entry.fg
                    }
                }
            }
        }
    }
}
