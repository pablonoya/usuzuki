import QtQuick
import QtQuick.Layouts

import qs.theme
import qs.services

Rectangle {
    id: asusctlDetail
    implicitHeight: asusctlProfile.menuOpened ? column.implicitHeight + 16 : 0
    color: Theme.black
    border.color: Theme.focus
    radius: 12
    clip: true

    Layout.leftMargin: 4
    Layout.rightMargin: 8

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 100
        }
    }

    component OptionBtn: Rectangle {
        implicitWidth: label.implicitWidth + 16
        implicitHeight: label.implicitHeight + 4
        color: active ? background : hover.hovered ? Theme.focus : Theme.background
        radius: active ? height / 2 : 4

        property color background: Theme.accent
        property alias text: label.text
        property bool active: false

        Text {
            id: label
            anchors.centerIn: parent
            color: parent.active ? Theme.black : Theme.foreground
            font.family: "Manrope Medium"
        }
        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }
        Behavior on radius {
            NumberAnimation {
                duration: 150
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }
    }

    ColumnLayout {
        id: column
        spacing: 4
        anchors {
            fill: parent
            topMargin: 8
            bottomMargin: 8
            leftMargin: 12
            rightMargin: 12
        }

        Text {
            text: "Power profile"
            color: Theme.foreground
            font.pixelSize: 14
        }

        RowLayout {
            spacing: 4

            OptionBtn {
                text: "Quiet"
                background: Theme.green
                active: AsusctlService.profileName == "Quiet"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AsusctlService.setProfile("Quiet")
                }
            }
            OptionBtn {
                text: "Balanced"
                background: Theme.cyan
                active: AsusctlService.profileName == "Balanced"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AsusctlService.setProfile("Balanced")
                }
            }
            OptionBtn {
                text: "Performance"
                background: Theme.blue
                active: AsusctlService.profileName == "Performance"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AsusctlService.setProfile("Performance")
                }
            }
        }

        Text {
            text: "Graphics mode"
            color: Theme.foreground
            font.pixelSize: 14

            Layout.topMargin: 4
            Layout.fillWidth: true
        }

        RowLayout {
            spacing: 4

            OptionBtn {
                text: "Integrated"
                active: AsusctlService.graphicsMode == "Integrated"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AsusctlService.setGraphicsMode("Integrated")
                }
            }

            OptionBtn {
                text: "Hybrid"
                background: Theme.green
                active: AsusctlService.graphicsMode == "Hybrid"
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AsusctlService.setGraphicsMode("Hybrid")
                }
            }
        }
    }
}
