pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property color background
    Behavior on background {
        ColorAnimation {
            duration: 100
        }
    }
    property bool running: true
    property real spacing: 32

    property alias text: templateText.text
    property alias foreground: templateText.color
    property alias font: templateText.font

    readonly property real textWidth: templateText.contentWidth
    readonly property real copyWidth: textWidth + spacing
    readonly property bool scrolling: running && text.length > 0 && width > 0 && textWidth > width + 1
    readonly property real fadeEdge: Math.min(8 / width, 0.5)

    // enough to cover the viewport, plus one to wrap into
    readonly property int copies: !scrolling ? 1 : Math.ceil((width + spacing) / copyWidth) + 1

    property real phase: 0

    clip: true
    implicitWidth: root.textWidth
    implicitHeight: templateText.contentHeight

    Text {
        id: templateText
        visible: false
    }

    NumberAnimation on phase {
        id: scrollAnimation
        running: root.scrolling
        loops: Animation.Infinite
        from: 0
        to: root.copyWidth
        duration: root.copyWidth / 30 * 1000
    }

    // Restart instead of resuming, so the text always begins flush left.
    onCopyWidthChanged: {
        if (scrollAnimation.running)
            scrollAnimation.restart()
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        x: root.scrolling ? -root.phase : 0 // phase keeps its last value when stopped
        spacing: root.spacing

        Repeater {
            model: root.copies

            delegate: Text {
                text: root.text
                color: root.foreground
                font: root.font
            }
        }
    }

    Rectangle {
        z: 10
        anchors.fill: parent
        visible: root.scrolling

        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0.0
                color: root.background
            }
            GradientStop {
                position: root.fadeEdge
                color: "transparent"
            }
            GradientStop {
                position: 1.0 - root.fadeEdge
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: root.background
            }
        }
    }
}
