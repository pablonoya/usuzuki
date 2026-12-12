pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris

import qs.services
import qs.theme
import qs.components

WrapperRectangle {
    id: root
    implicitWidth: 280
    margin: 12
    topMargin: 8
    bottomMargin: 8
    radius: 12
    readonly property var colors: DominantcolorsService.playerColors[currentPlayer?.dbusName]
    readonly property color foreground: colors?.fg ?? Theme.foreground

    color: colors?.bg ?? Theme.background
    border.width: 2
    border.color: Theme.focus

    visible: Mpris.players?.values.length > 0

    readonly property MprisPlayer currentPlayer: Mpris.players?.values[0]

    ColumnLayout {
        spacing: 4

        RowLayout {
            spacing: 8

            ColumnLayout {
                spacing: 0

                Text {
                    text: root.currentPlayer?.trackTitle ?? "No media"
                    color: root.foreground
                    font.family: Theme.font.family
                    elide: Text.ElideRight
                    maximumLineCount: 1

                    Layout.fillWidth: true
                }

                Text {
                    text: root.currentPlayer?.trackArtist ?? "Unknown artist"
                    color: root.foreground
                    opacity: 0.8
                    font.family: Theme.font.family
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    maximumLineCount: 1

                    Layout.fillWidth: true
                }

                MediaControls {
                    player: root.currentPlayer
                    foreground: root.foreground
                    background: root.color
                }
            }

            Image {
                source: root.currentPlayer?.trackArtUrl
                fillMode: Image.PreserveAspectCrop
                sourceSize.height: 56

                Layout.preferredHeight: 56
            }
        }
    }
}
