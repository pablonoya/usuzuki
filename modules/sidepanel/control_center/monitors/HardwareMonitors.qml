import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.theme

ColumnLayout {
    spacing: 8

    WrapperRectangle {
        margin: 8
        leftMargin: 12
        rightMargin: 12
        color: Theme.black
        radius: 16

        Layout.alignment: Qt.AlignTop
        Layout.fillWidth: true

        HardwareMeter {
            label: "RAM"
            formattedValue: {
                const factor = 1024 * 1024;
                const used = HardwareMonitorService.ramUsed / factor;
                const total = HardwareMonitorService.ramTotal / factor;

                return `${used.toFixed(2)} / ${total.toFixed(2)} GB`;
            }
            from: 0
            to: HardwareMonitorService.ramTotal
            value: HardwareMonitorService.ramUsed
            icon: "\u{f7a3}"
            background: Theme.uranus
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0.0
                    color: Theme.uranus
                }
                GradientStop {
                    position: 0.8
                    color: Theme.moon
                }
                GradientStop {
                    position: 1.0
                    color: Theme.yellow
                }
            }
        }
    }

    WrapperRectangle {
        margin: 8
        leftMargin: 12
        rightMargin: 12
        color: Theme.black
        radius: 16

        Layout.fillWidth: true

        ColumnLayout {
            spacing: 12
            HardwareMeter {
                label: "CPU load"
                formattedValue: `${HardwareMonitorService.cpuLoad.toFixed(2)} %`
                from: 0
                to: 102
                value: HardwareMonitorService.cpuLoad
                icon: "\u{e322}"
                background: Theme.blue
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: Theme.blue
                    }
                    GradientStop {
                        position: 0.6
                        color: Theme.magenta
                    }
                    GradientStop {
                        position: 0.9
                        color: Theme.red
                    }
                }
            }

            HardwareMeter {
                label: "CPU temp"
                formattedValue: `${HardwareMonitorService.cpuTemp}°C`
                from: 0
                to: 110
                value: HardwareMonitorService.cpuTemp
                icon: "\u{e1ff}"
                background: Theme.cyan
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: Theme.cyan
                    }
                    GradientStop {
                        position: 0.65
                        color: Theme.moon
                    }
                    GradientStop {
                        position: 1.0
                        color: Theme.red
                    }
                }
            }
        }
    }

    WrapperRectangle {
        margin: 8
        leftMargin: 12
        rightMargin: 12
        radius: 12
        color: Theme.black

        visible: HardwareMonitorService.dGpuLoad > 0 && HardwareMonitorService.dGpuTemp > 0

        Layout.fillWidth: true

        ColumnLayout {
            spacing: 12
            HardwareMeter {
                label: "dGPU load"
                formattedValue: `${HardwareMonitorService.dGpuLoad} %`
                from: 0
                to: 105
                value: HardwareMonitorService.dGpuLoad
                icon: "\u{e322}"
                background: Theme.green
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: Theme.green
                    }
                    GradientStop {
                        position: 0.75
                        color: Theme.blue
                    }
                    GradientStop {
                        position: 0.9
                        color: Theme.magenta
                    }
                }
            }

            HardwareMeter {
                label: "dGPU temp"
                formattedValue: `${HardwareMonitorService.dGpuTemp}°C`
                from: 0
                to: 110
                value: HardwareMonitorService.dGpuTemp
                icon: "\u{e1ff}"
                background: Theme.cyan
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: Theme.cyan
                    }
                    GradientStop {
                        position: 0.6
                        color: Theme.yellow
                    }
                    GradientStop {
                        position: 0.9
                        color: Theme.red
                    }
                }
            }
        }
    }
}
