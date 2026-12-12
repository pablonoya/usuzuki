pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.state

Singleton {
    id: root

    property int ramTotal: 0
    property int ramUsed: 0

    property real cpuTemp: 0

    property real cpuIdlePrev: 0
    property real cpuUsagePrev: 0
    property real cpuLoad: 0

    property int dGpuTemp: 0
    property int dGpuLoad: 0

    Process {
        id: getUsedMemory
        running: true
        command: ["sh", "-c", "free --kilo | grep Mem | awk '{print $2, $3}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [total, used] = this.text.split(" ");
                root.ramTotal = parseInt(total);
                root.ramUsed = parseInt(used);
            }
        }
    }

    Process {
        id: cpuTempProcess
        running: true
        command: ["cat", "/sys/class/thermal/thermal_zone0/temp"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.cpuTemp = parseInt(this.text.replace("\n", "")) / 1000;
            }
        }
    }

    Process {
        id: cpuUsageProcess
        running: true
        command: ["sh", "-c", "cat /proc/stat | grep '^cpu ' | awk '{print $2+$3+$4+$5+$6+$7+$8+$9+$10, $5}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                let [total, idle] = this.text.replace("\n", "").split(" ");

                total = parseInt(total);
                idle = parseInt(idle);

                const diffIdle = idle - root.cpuIdlePrev;
                const diffTotal = total - root.cpuUsagePrev;
                const diffUsage = (1000 * (diffTotal - diffIdle) / diffTotal + 5) / 10;

                root.cpuIdlePrev = idle;
                root.cpuUsagePrev = total;

                root.cpuLoad = diffUsage;
            }
        }
    }

    Process {
        id: dGpuTempProcess
        running: true
        command: ["sh", "-c", "nvidia-smi -q -d TEMPERATURE | grep 'GPU Current Temp' | awk '{print \$5}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.dGpuTemp = parseInt(this.text);
            }
        }
    }

    Process {
        id: dGpuLoadProcess
        running: true
        command: ["sh", "-c", "nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.dGpuLoad = parseInt(this.text.replace("\n", ""));
            }
        }
    }

    Timer {
        interval: 3000
        running: GlobalState.controlCenterIndex == 1
        repeat: GlobalState.controlCenterIndex == 1
        onTriggered: getUsedMemory.running = true
    }

    Timer {
        interval: 2000
        running: GlobalState.controlCenterIndex == 1
        repeat: GlobalState.controlCenterIndex == 1
        onTriggered: cpuTempProcess.running = true
    }

    Timer {
        interval: 1000
        running: GlobalState.controlCenterIndex == 1
        repeat: GlobalState.controlCenterIndex == 1
        onTriggered: cpuUsageProcess.running = true
    }

    Timer {
        interval: 2000
        running: GlobalState.controlCenterIndex == 1
        repeat: GlobalState.controlCenterIndex == 1
        onTriggered: {
            dGpuTempProcess.running = true;
            dGpuLoadProcess.running = true;
        }
    }
}
