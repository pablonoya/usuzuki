import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.theme
import qs.state
import qs.utils

Button {
    id: button
    implicitHeight: 28
    padding: 0
    leftPadding: 8
    rightPadding: 8

    readonly property color colorByHour: ColorUtils.colorByHour(clock.date.getHours())

    readonly property string colorizedTime: {
        const weekday = Qt.formatDateTime(clock.date, "ddd")
        const day = Qt.formatDateTime(clock.date, "dd")
        const hour = Qt.formatDateTime(clock.date, "HH")
        const minute = Qt.formatDateTime(clock.date, "mm")

        const dot = `<font color="${colorByHour}"><b>.</b></font>`
        const comma = `<font color="${colorByHour}"><b>,</b></font>`
        const colon = `<font color="${colorByHour}"><b>:</b></font>`

        return `${weekday}${dot} ${day}${comma} ${hour}${colon}${minute}`
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    contentItem: RowLayout {
        id: datetime
        spacing: 4
        Text {
            text: button.colorizedTime
            color: Theme.foreground
            font.family: "Manrope Medium"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
        }
        Text {
            text: GlobalState.doNotDisturb ? "\u{e7f6}" : "\u{e7f4}"
            font.family: "Material Symbols Rounded"
            color: GlobalState.doNotDisturb ? Theme.magenta : Theme.yellow
            renderType: Text.NativeRendering
            font.pixelSize: 17
            font.variableAxes: {
                "FILL": GlobalState.panelVisible ? 1 : 0
            }
        }
    }

    background: Rectangle {
        implicitWidth: datetime.implicitWidth
        color: {
            if (button.hovered)
                return button.colorByHour.darker(2.2)
            return GlobalState.panelVisible ? button.colorByHour.darker(3) : Theme.background
        }
        radius: GlobalState.panelVisible ? 8 : 16
        border.width: 2
        border.color: GlobalState.panelVisible ? button.colorByHour.darker(1.4) : Theme.focus

        Behavior on radius {
            NumberAnimation {
                duration: 100
            }
        }

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }
    }

    onClicked: {
        GlobalState.panelVisible = !GlobalState.panelVisible
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
