pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root
    property var playerColors: ({})

    Component {
        id: extractorComponent

        Process {
            id: proc
            property string dbusName

            stdout: StdioCollector {
                onStreamFinished: {
                    const colors = this.text.trim().split("\n")
                    if (colors.length >= 2 && colors[0]) {
                        root.playerColors[proc.dbusName] = {
                            bg: colors[0],
                            fg: colors[1]
                        }
                        root.playerColorsChanged()
                    }
                }
            }

            onExited: code => {
                if (code !== 0)
                    console.error("dominantcolors failed for", proc.dbusName, "code:", code)
                proc.destroy()
            }
        }
    }

    function djb2Hash(str) {
        let hash = 5381
        for (let i = 0; i < str.length; i++) {
            hash = (hash << 5) + hash + str.charCodeAt(i)
        }
        return (hash >>> 0).toString(16)
    }

    function artUrlChanged(player: MprisPlayer) {
        if (!player.trackArtUrl) {
            console.error(`No artUrl for ${player.dbusName}`)
            return
        }

        let command
        if (player.trackArtUrl.startsWith("http://") || player.trackArtUrl.startsWith("https://")) {
            const imgFilename = `${player.trackArtist}_${player.trackAlbum || player.trackTitle}`
            const filepath = `/tmp/${djb2Hash(imgFilename)}`
            const script = 'curl -s -L --user-agent "Mozilla/5.0 (X11 Linux x86_64) AppleWebKit/537.36" --skip-existing -o "$1" "$2" && "$HOME/.local/bin/dominantcolors" -c 3.2 "$1"'
            command = ["sh", "-c", script, "sh", filepath, player.trackArtUrl]
        } else if (player.trackArtUrl.startsWith("file://")) {
            const localPath = decodeURIComponent(player.trackArtUrl.substring(7))
            command = ["sh", "-c", '"$HOME/.local/bin/dominantcolors" -c 3.2 "$1"', "sh", localPath]
        } else {
            console.error("Unknown artUrl format", player.trackArtUrl)
            return
        }

        const proc = extractorComponent.createObject(root, {
            dbusName: player.dbusName,
            command: command
        })
        proc.running = true
    }

    function connectAllPlayers() {
        for (const player of Mpris.players.values) {
            player.onTrackArtUrlChanged.connect(() => {
                root.artUrlChanged(player)
            })

            // first call
            root.artUrlChanged(player)
        }
    }

    Component.onCompleted: {
        Mpris.players.objectInsertedPost.connect((player, index) => {
            player.onTrackArtUrlChanged.connect(() => {
                root.artUrlChanged(player)
            })
        })

        if (Mpris.players?.values.length > 0)
            connectAllPlayers()
    }
}
