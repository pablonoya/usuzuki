import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

import qs.theme
import qs.components

Button {
    id: button
    text: text
    property string iconText
    property color bg: Theme.focus
    property color fg: Theme.foreground
    property real radius: 0
    property real topLeftRadius
    property real topRightRadius
    property real bottomLeftRadius
    property real bottomRightRadius

    Layout.fillWidth: true

    contentItem: RowLayout {
        spacing: 4

        Text {
            text: button.iconText
            visible: !!button.iconText
            color: button.fg
            renderType: Text.NativeRendering
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            font.variableAxes: {
                "FILL": 1
            }
            horizontalAlignment: Text.AlignHCenter

            Layout.preferredWidth: 24
        }

        ScrollingText {
            Layout.preferredHeight: 20
            text: button.text
            visible: !!button.text
            foreground: button.fg
            background: button.hovered ? button.bg.lighter(1.1) : button.bg
            font.family: Theme.font.family + " Medium"
            font.pixelSize: Theme.font.pixelSize

            Layout.fillWidth: true
        }
    }

    background: Rectangle {
        implicitHeight: 36
        color: button.hovered ? button.bg.lighter(1.1) : button.bg

        topLeftRadius: button.topLeftRadius || button.radius
        topRightRadius: button.topRightRadius || button.radius
        bottomLeftRadius: button.bottomLeftRadius || button.radius
        bottomRightRadius: button.bottomRightRadius || button.radius

        Layout.fillWidth: true

        Behavior on topLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }
        Behavior on topRightRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }
        Behavior on bottomLeftRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }
        Behavior on bottomRightRadius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
