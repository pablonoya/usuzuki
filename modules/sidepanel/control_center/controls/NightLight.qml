import Quickshell
import Quickshell.Io

import qs.theme

FlatButton {
    id: nightLight
    iconText: "\u{ef44}"
    text: "Night light"
    bg: active ? Theme.moon : Theme.focus
    fg: active ? Theme.moon.darker(3) : Theme.foreground
    radius: active ? 12 : 20

    property bool active: false

    Process {
        id: sunsetr
        command: ["pgrep", "sunsetr"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                active = this.text !== "";
            }
        }
    }

    onClicked: () => {
        if (active) {
            Quickshell.execDetached(["sunsetr", "stop"]);
        } else {
            Quickshell.execDetached("sunsetr");
            sunsetr.running = true;
        }
        active = !active;
    }
}
