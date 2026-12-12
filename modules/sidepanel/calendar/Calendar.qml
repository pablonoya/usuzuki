pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import qs.state
import qs.theme
import qs.components

WrapperRectangle {
    id: root
    margin: 4

    implicitWidth: 320
    color: Theme.black
    radius: 16
    border.width: 2
    border.color: Theme.focus

    x: GlobalState.panelVisible ? 0 : implicitWidth + 4

    Behavior on x {
        NumberAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }

    ColumnLayout {
        spacing: 4

        Connections {
            target: GlobalState
            function onPanelVisibleChanged() {
                if (GlobalState.panelVisible)
                    monthGrid.changeMonth("current")
            }
        }

        RowLayout {
            spacing: 2

            Text {
                text: monthGrid.title.charAt(0).toUpperCase() + monthGrid.title.slice(1)
                font.family: Theme.font.family + " Medium"
                color: Theme.foreground

                Layout.fillWidth: true
                Layout.leftMargin: 6
            }

            MaterialIconButton {
                text: "\u{f46b}"
                padding: 0
                pixelSize: 18
                backgroundColor: Theme.black
                onClicked: monthGrid.changeMonth("previous")
            }
            MaterialIconButton {
                text: "\u{e935}"
                padding: 1
                pixelSize: 18
                backgroundColor: Theme.black
                onClicked: monthGrid.changeMonth("current")
            }
            MaterialIconButton {
                text: "\u{f46a}"
                padding: 0
                pixelSize: 18
                backgroundColor: Theme.black
                onClicked: monthGrid.changeMonth("next")
            }
        }

        RowLayout {
            spacing: 0
            Repeater {
                id: dayRow
                model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

                Text {
                    required property var modelData
                    text: modelData
                    color: Theme.foreground
                    horizontalAlignment: Text.AlignHCenter

                    font.family: Theme.font.family + " Medium"

                    Layout.preferredWidth: 44
                }
            }
        }

        MonthGrid {
            id: monthGrid
            locale: Qt.locale("en_GB")
            spacing: 1

            function changeMonth(action: string) {
                const date = action === "current" ? new Date() : new Date(monthGrid.year, monthGrid.month + (action === "next" ? 1 : -1), 1)
                monthGrid.month = date.getMonth()
                monthGrid.year = date.getFullYear()
            }

            delegate: CalendarCell {
                color: mouseArea.containsMouse ? Theme.accent.darker(2) : Theme.black
                selectedMonth: monthGrid.month

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    visible: !!GcalendarService.events[parent.date]
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onHoveredChanged: {
                        details.date = parent.date
                        details.calendarCell = parent
                        details.visible = containsMouse
                    }
                }
            }
        }

        PopupWindow {
            id: details
            property string date
            property var calendarCell
            anchor {
                item: calendarCell || null
                rect.x: -4
                rect.y: parseInt(calendarCell?.height ?? 0)
            }
            implicitWidth: container.width
            implicitHeight: container.height
            color: "transparent"

            Rectangle {
                id: container
                opacity: parent.visible ? 1 : 0
                width: column.implicitWidth + 16
                height: column.implicitHeight + 12
                color: Theme.background
                radius: 8
                border.width: 1
                border.color: Theme.focus

                ColumnLayout {
                    id: column
                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        model: GcalendarService.events[details.date]
                        EventDetail {}
                    }
                }

                Behavior on opacity {
                    OpacityAnimator {
                        duration: 150
                    }
                }
            }
        }
    }
}
