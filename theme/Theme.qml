pragma Singleton

import QtQuick

QtObject {
    readonly property font font: Qt.font({
        family: 'Manrope',
        pixelSize: 14
    })

    readonly property color foreground: "#f2f0fd"
    readonly property color background: "#303943"
    readonly property color focus: "#455361"
    readonly property color black: "#232a31"
    readonly property color red: "#f56684"
    readonly property color green: "#7cd5a1"
    readonly property color yellow: "#f7df6e"
    readonly property color moon: "#f5eb94"
    readonly property color blue: "#55b8e2"
    readonly property color magenta: "#d7b8ea"
    readonly property color pluto: "#efa3ce"
    readonly property color cyan: "#61d6c6"
    readonly property color chibimoon: "#fabdd4"
    readonly property color uranus: "#f5d1a3"

    readonly property color accent: Theme.blue
}
