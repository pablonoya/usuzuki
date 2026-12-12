// Based on https://github.com/alvaniss/privacy-dots/

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool micActive: false
    property bool scrActive: false
    property bool camActive: false

    property string micApp: ""
    property string scrApp: ""
    property string camApp: ""

    // One pw-dump per tick, reused by every query below.
    Process {
        id: poll
        running: true
        command: ["sh", "-c", [
            `dump=$(pw-dump 2>/dev/null)`,
            `echo "$dump" | jq -r '[.[] | select(.type=="PipeWire:Interface:Node" and (.info.props."media.class"=="Audio/Source" or .info.props."media.class"=="Audio/Source/Virtual") and (.info.state=="running" or .state=="running"))] | if length > 0 then 1 else 0 end'`,
            `echo "$dump" | jq -r '[.[] | select(.type=="PipeWire:Interface:Node" and .info.props."media.class"=="Stream/Input/Audio" and (.info.state=="running" or .state=="running")) | .info.props."node.name"] | unique | join(", ")'`,
            `echo "$dump" | jq -r 'if any(.[]; .info?.props? and (.info.props."media.name"? // "" | test("^(xdph-streaming|gsr-default|game capture)"))) then 1 else 0 end'`,
            `echo "$dump" | jq -r '[.[] | select(.type=="PipeWire:Interface:Node" and (.info.props."media.class"=="Stream/Input/Video" or .info.props."media.name"=="gsr-default_output" or .info.props."media.name"=="game capture") and (.info.state=="running" or .state=="running")) | .info.props."media.name"] | unique | join(", ")'`,
            `if fuser /dev/video* 2>/dev/null | grep -q .; then echo 1; else echo 0; fi`,
            `for dev in /dev/video*; do [ -e "$dev" ] && fuser "$dev" 2>/dev/null; done | tr ' ' '\\n' | sort -u | xargs -r -I{} ps -p {} -o comm= 2>/dev/null | sort -u | paste -sd ', '`
        ].join("\n")]
        stdout: StdioCollector {
            onStreamFinished: {
                const [mic, micApp, scr, scrApp, cam, camApp] = this.text.split("\n");
                root.micActive = mic === "1";
                root.scrActive = scr === "1";
                root.camActive = cam === "1";
                root.micApp = micApp ?? "";
                root.scrApp = scrApp ?? "";
                root.camApp = camApp ?? "";
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: poll.running = true
    }
}
