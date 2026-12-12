import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

import qs.theme

Rectangle {
    height: 28
    visible: anyActive
    implicitWidth: anyActive ? row.implicitWidth + 8 : 0
    color: Theme.background
    radius: height / 2
    clip: true
    border.width: 2
    border.color: Theme.focus

    readonly property bool anyActive: PrivacyDotsService.micActive || PrivacyDotsService.scrActive || PrivacyDotsService.camActive

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 250
            easing: Easing.InOutCubic
        }
    }

    component Dot: Rectangle {
        id: dot
        property color foreground
        property alias icon: icon.text
        property alias label: label.text
        signal clicked

        height: 20
        implicitWidth: row.implicitWidth + 8
        color: mouseArea.containsMouse ? foreground.darker(2.2) : Theme.background
        radius: height / 2

        RowLayout {
            id: row
            spacing: 4

            anchors.centerIn: parent

            Text {
                id: icon
                renderType: Text.NativeRendering
                color: dot.foreground
                font.family: "Material Symbols Outlined"
                font.pixelSize: 16
            }

            Text {
                id: label
                visible: text
                color: dot.foreground
                font.family: Theme.font + " Medium"
                font.pixelSize: Theme.font.pixelSize
            }
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: dot.clicked()
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Dot {
            visible: PrivacyDotsService.micActive
            label: PrivacyDotsService.micApp
            icon: Pipewire.defaultAudioSource?.audio?.muted ? "\u{e02b}" : "\u{e029}"
            foreground: Theme.green
            onClicked: {
                Pipewire.defaultAudioSource.audio.muted = !Pipewire.defaultAudioSource.audio.muted
            }

            PwObjectTracker {
                objects: [Pipewire.defaultAudioSource]
            }
        }

        Dot {
            visible: PrivacyDotsService.scrActive
            icon: "\u{e0e2}"
            label: PrivacyDotsService.scrApp
            foreground: Theme.cyan
            onClicked: {}
        }

        Dot {
            visible: PrivacyDotsService.camActive
            icon: "\u{e04b}"
            label: PrivacyDotsService.camApp
            foreground: Theme.blue
            onClicked: {}
        }
    }
}
