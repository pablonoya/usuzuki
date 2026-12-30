import QtQuick
import QtQuick.Controls.Basic

import qs.theme

Slider {
    id: slider
    from: 0
    to: 100
    padding: 0

    property color bg
    property color handleBorderColor: Theme.black
    property var onWheel

    background: Rectangle {
        x: slider.leftPadding
        y: slider.topPadding + slider.availableHeight / 2 - height / 2
        implicitWidth: 100
        width: slider.availableWidth
        height: 8
        radius: height / 2
        color: {
            let Qcolor = Qt.color(slider.bg)
            Qcolor.a = 0.5
            return Qcolor
        }

        Rectangle {
            width: slider.visualPosition * parent.width
            height: parent.height
            color: slider.bg
            radius: 8
        }
    }

    handle: Rectangle {
        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
        y: slider.topPadding + slider.availableHeight / 2 - height / 2
        implicitWidth: 18
        implicitHeight: 18
        color: slider.bg
        radius: width / 2
        border {
            color: slider.handleBorderColor
            width: 2
        }

        Behavior on implicitHeight {
            NumberAnimation {
                duration: 50
            }
        }

        Behavior on implicitWidth {
            NumberAnimation {
                duration: 100
            }
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: slider.width - 7
        width: 4
        height: 4
        radius: height / 2
        color: slider.bg
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onHoveredChanged: {
            if (containsMouse) {
                slider.handle.implicitWidth = 22
                slider.handle.implicitHeight = 22
            } else {
                slider.handle.implicitWidth = 20
                slider.handle.implicitHeight = 20
            }
        }

        onPressed: mouse => {
            mouse.accepted = false
        }

        onWheel: event => slider.onWheel(event)
    }
}
