import QtQuick
import QtQuick.Layouts

import qs.theme

Rectangle {
    id: cell
    required property var model
    property int selectedMonth
    property string date: cell.model.date.toISOString().split("T")[0]

    width: column.implicitWidth + 7
    height: column.implicitHeight + 6
    radius: 8

    Behavior on color {
        ColorAnimation {
            duration: 100
        }
    }

    ColumnLayout {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Rectangle {
            id: day
            property bool isCurrentDate: new Date().toDateString() === cell.model.date.toDateString()
            implicitWidth: 36
            implicitHeight: dayText.implicitHeight - 1
            color: isCurrentDate ? Theme.accent : "transparent"
            radius: height / 2

            Layout.alignment: Qt.AlignHCenter | Qt.AlignTop

            Text {
                id: dayText
                anchors.fill: parent
                opacity: cell.model.month === cell.selectedMonth ? 1 : 0.7
                text: cell.model.day
                color: day.isCurrentDate ? Theme.black : Theme.foreground
                horizontalAlignment: Text.AlignHCenter
                font {
                    family: Theme.font.family + " Medium"
                    bold: day.isCurrentDate
                    pixelSize: 14
                }
            }
        }

        RowLayout {
            id: eventDots
            spacing: 2
            Layout.preferredHeight: 4

            Layout.alignment: Qt.AlignCenter

            // Show up to 4 events
            Repeater {
                model: GcalendarService.events[cell.date]?.slice(0, 4)
                Rectangle {
                    required property var modelData
                    width: 4
                    height: 4
                    radius: 1
                    color: modelData.calendar_color
                }
            }
        }
    }
}
