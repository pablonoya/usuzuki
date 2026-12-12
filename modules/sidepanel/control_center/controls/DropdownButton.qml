import QtQuick
import QtQuick.Controls

import qs.theme
import qs.state

Button {
    id: control
    padding: 0

    property bool opened: false
    property color fg: Theme.foreground
    property color bg: Theme.focus

    property real topLeftRadius: 4
    property real topRightRadius: 4
    property real bottomLeftRadius: 4
    property real bottomRightRadius: 4

    function close(): void {
        if (control.opened) {
            control.clicked()
        }
    }

    Connections {
        target: GlobalState
        function onPanelVisibleChanged() {
            if (!GlobalState.panelVisible) {
                control.close()
            }
        }
    }

    contentItem: Text {
        text: "\u{e313}"
        rotation: control.opened ? 180 : 0
        font.pointSize: 16
        color: control.fg
        font.family: "Material Symbols Rounded"
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        Behavior on rotation {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
    }

    background: Rectangle {
        implicitWidth: control.opened ? 32 : 36
        implicitHeight: control.opened ? 32 : 36
        color: control.hovered ? control.bg.lighter(1.1) : control.bg
        topLeftRadius: control.opened ? 18 : control.topLeftRadius
        bottomLeftRadius: control.opened ? 18 : control.bottomLeftRadius
        topRightRadius: control.opened ? 18 : control.topRightRadius
        bottomRightRadius: control.opened ? 18 : control.bottomRightRadius

        Behavior on implicitWidth {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
        Behavior on topLeftRadius {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
        Behavior on bottomLeftRadius {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
        Behavior on topRightRadius {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
        Behavior on bottomRightRadius {
            NumberAnimation {
                duration: 100
                easing.type: Easing.Linear
            }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }
}
