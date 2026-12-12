import QtQuick
import QtQuick.Controls.Basic

import qs.theme

Button {
    id: button

    topInset: 0
    bottomInset: 0
    leftInset: 0
    rightInset: 0

    property real pixelSize: 16
    property color backgroundColor: Theme.background
    property color hoverColor: Theme.focus
    property color hoverForegroundColor: this.foreground
    property color foreground: Theme.foreground
    property alias border: bg.border
    property real radius: background.width / 2
    property real filled: 0

    contentItem: Text {
        text: button.text
        color: button.hovered ? button.hoverForegroundColor : button.foreground
        renderType: Text.NativeRendering
        font {
            family: "Material Symbols Rounded"
            pixelSize: button.pixelSize
            variableAxes: {
                "FILL": button.filled
            }
        }
    }

    background: Rectangle {
        id: bg
        color: button.hovered ? button.hoverColor : button.backgroundColor
        radius: button.radius

        Behavior on radius {
            NumberAnimation {
                duration: 100
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: 100
                easing.type: Easing.InOutQuad
            }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
