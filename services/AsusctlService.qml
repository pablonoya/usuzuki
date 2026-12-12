pragma Singleton

import QtQuick
import Quickshell.Io

Item {
    id: service
    property string profileName: "Profile"
    property string graphicsMode: "Integrated"
    readonly property var profiles: ["Quiet", "Balanced", "Performance"]

    Process {
        id: profileProc
        command: ["sh", "-c", "asusctl profile get | grep 'Active profile: ' | awk '{print $NF}' | tr -d '\n'"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: service.profileName = this.text
        }
    }

    Process {
        id: nextProfileProc
        command: ["asusctl", "profile", "next"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: profileProc.running = true
        }
    }

    Process {
        id: graphicsModeProc
        command: ["sh", "-c", "supergfxctl -g | tr -d '\n'"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: service.graphicsMode = this.text
        }
    }

    Process {
        id: setProfileProc
        property string profile: ""
        command: ["asusctl", "profile", "set", profile]
        running: false
        stdout: StdioCollector {
            onStreamFinished: profileProc.running = true
        }
    }

    Process {
        id: setGraphicsModeProc
        property string mode: ""
        command: ["supergfxctl", "-m", mode]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                service.graphicsMode = setGraphicsModeProc.mode;
                notifyLogout.running = true;
            }
        }
    }

    Process {
        id: notifyLogout
        command: ["notify-send", "Graphics mode", "Switched to " + setGraphicsModeProc.mode + ". A logout is required."]
        running: false
    }

    function next() {
        nextProfileProc.running = true;
    }

    function prev() {
        const i = profiles.indexOf(profileName);
        setProfile(profiles[(i <= 0 ? profiles.length : i) - 1]);
    }

    function setProfile(profile) {
        setProfileProc.profile = profile;
        setProfileProc.running = true;
    }

    function setGraphicsMode(mode) {
        setGraphicsModeProc.mode = mode;
        setGraphicsModeProc.running = true;
    }

}
