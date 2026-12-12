pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property int current: 0

    Process {
        id: getBrightness
        running: true
        command: ["sh", "-c", "brightnessctl i | grep -o '[0-9]*%'"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.current = Math.round(this.text.replace(/%/, ''));
            }
        }
    }

    Process {
        id: setBrightness
        property string value
        command: ["brightnessctl", "-q", "s", value]
        onExited: code => {
            getBrightness.running = true;
        }
    }

    function set(value) {
        setBrightness.value = value;
        setBrightness.running = true;
    }

    IpcHandler {
        target: "brightness"

        function increment() {
            root.set("5%+")
        }

        function decrement() {
            root.set("5%-")
        }
    }
}
