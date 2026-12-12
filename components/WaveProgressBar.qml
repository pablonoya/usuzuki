import QtQuick

import qs.state
import qs.theme

Item {
    id: bar
    implicitHeight: 24
    property real value: 0
    property real from: 0
    property real to: 100
    property color fg: Theme.accent
    property color bg: Theme.background
    property real strokeWidth: 8
    property bool playing: false
    property bool dragging: barMouse.pressed
    property real internalValue: 0

    signal seeked(real value)

    readonly property bool hovered: barMouse.containsMouse || barMouse.pressed
    readonly property real targetValue: dragging ? internalValue : value
    // Declarative binding: animValue tracks targetValue, animated when not dragging.
    // Never assign to animValue imperatively — that would break this binding.
    property real animValue: targetValue
    Behavior on animValue {
        enabled: !bar.dragging
        NumberAnimation {
            duration: 80
            easing.type: Easing.OutCubic
        }
    }
    readonly property real _fillWidth: ((bar.animValue - bar.from) / (bar.to - bar.from)) * bar.width

    function _updateFromMouse(mouseX) {
        var newVal = Math.max(bar.from, Math.min(bar.to, bar.from + (mouseX / bar.width) * (bar.to - bar.from)))
        bar.internalValue = newVal
        bar.seeked(newVal)
    }
    property real _phase: 0
    NumberAnimation on _phase {
        from: 0
        to: Math.PI * 2
        duration: 1200
        loops: Animation.Infinite
        running: GlobalState.panelVisible && bar.playing && !bar.dragging
    }
    property real _waveAmount: 0.0
    Behavior on _waveAmount {
        NumberAnimation {
            duration: 400
            easing.type: Easing.InOutSine
        }
    }
    onPlayingChanged: _waveAmount = (playing && !dragging) ? 1.0 : 0.0

    property color _strokeColor: hovered ? Qt.lighter(bar.fg, 1.1) : bar.fg
    Behavior on _strokeColor {
        ColorAnimation {
            duration: 150
        }
    }

    Rectangle {
        opacity: 0.5
        x: Math.max(0, bar._fillWidth)
        width: Math.max(0, parent.width - x)
        height: bar.strokeWidth
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: bar.hovered ? bar.fg.lighter(1.1) : bar.fg
        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    Rectangle {
        x: parent.width - 6
        width: 4
        height: 4
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: bar.hovered ? bar.fg.lighter(1.1) : bar.fg
        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    Canvas {
        id: waveCanvas
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            if (bar._fillWidth < 0)
                return

            const cy = height / 2
            const amp = 3.2 * bar._waveAmount
            const freq = 0.16
            const startX = bar.strokeWidth / 2
            const endX = Math.min(bar._fillWidth, width - bar.strokeWidth / 2)

            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.beginPath()
            ctx.lineWidth = bar.strokeWidth
            ctx.lineCap = "round"
            ctx.strokeStyle = bar._strokeColor

            if (bar._waveAmount > 0) {
                for (let x = startX; x <= endX; x++) {
                    const y = cy + Math.sin(x * freq + bar._phase) * amp
                    if (x === startX)
                        ctx.moveTo(x, y)
                    else
                        ctx.lineTo(x, y)
                }
            } else {
                ctx.moveTo(startX, cy)
                ctx.lineTo(endX, cy)
            }
            ctx.stroke()
        }

        Connections {
            target: bar
            function onAnimValueChanged() {
                waveCanvas.requestPaint()
            }
            function on_PhaseChanged() {
                waveCanvas.requestPaint()
            }
            function on_WaveAmountChanged() {
                waveCanvas.requestPaint()
            }
            function onHoveredChanged() {
                waveCanvas.requestPaint()
            }
            function on_StrokeColorChanged() {
                waveCanvas.requestPaint()
            }
        }
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        x: bar._fillWidth - (width * bar.value / bar.to) + 3
        width: (bar.hovered ? 21 : (bar.playing ? 20 : 18))
        height: (bar.hovered ? 21 : (bar.playing ? 20 : 18))
        radius: width / 2
        color: bar.hovered ? bar.fg.lighter(1.1) : bar.fg
        border.color: bar.bg
        border.width: 2

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }
        Behavior on height {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    MouseArea {
        id: barMouse
        anchors.fill: parent
        hoverEnabled: true

        // Track whether the user dragged so onClicked can skip duplicate work
        property bool _hasDragged: false
        // On press: snapshot the current animated value as the drag start point,
        // but do NOT jump the bar yet — let onClicked handle pure clicks with
        // the Behavior enabled (pressed=false → dragging=false → smooth animation).
        onPressed: mouse => {
            bar.internalValue = bar.animValue
            _hasDragged = false
        }
        onPositionChanged: mouse => {
            if (pressed) {
                _hasDragged = true
                bar._updateFromMouse(mouse.x)
            }
        }
        // onClicked fires after release (pressed=false → dragging=false → Behavior enabled → smooth)
        onClicked: mouse => {
            if (!_hasDragged)
                bar._updateFromMouse(mouse.x)
        }
    }
}
