import QtQuick
import QtQuick.Layouts

import qs.services
import qs.theme

RowLayout {
    id: asusctlProfile
    spacing: 2

    property bool menuOpened: false
    property var profileStyles: {
        "Quiet": {
            color: Theme.green,
            radius: 20
        },
        "Balanced": {
            color: Theme.cyan,
            radius: 16
        },
        "Performance": {
            color: Theme.blue,
            radius: 12
        }
    }

    property color foreground: {
        const color = profileStyles[AsusctlService.profileName]?.color;
        return color ? color.darker(3) : Theme.foreground;
    }
    property color background: {
        return profileStyles[AsusctlService.profileName]?.color ?? Theme.accent;
    }

    FlatButton {
        iconText: "\u{e9e4}"
        text: AsusctlService.profileName
        fg: asusctlProfile.foreground
        bg: asusctlProfile.background
        topLeftRadius: parent.profileStyles[AsusctlService.profileName]?.radius || 12
        bottomLeftRadius: parent.profileStyles[AsusctlService.profileName]?.radius || 12
        topRightRadius: 4
        bottomRightRadius: 4
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: mouse => {
                if (mouse.button == Qt.LeftButton)
                    AsusctlService.next();
                else
                    AsusctlService.prev();
            }
            onWheel: wheel.angleDelta.y < 0 ? AsusctlService.next() : AsusctlService.prev()
        }
    }

    DropdownButton {
        opened: asusctlProfile.menuOpened
        fg: asusctlProfile.foreground
        bg: asusctlProfile.background
        topLeftRadius: 4
        bottomLeftRadius: 4
        topRightRadius: asusctlProfile.profileStyles[AsusctlService.profileName]?.radius || 12
        bottomRightRadius: asusctlProfile.profileStyles[AsusctlService.profileName]?.radius || 12
        onClicked: asusctlProfile.menuOpened = !asusctlProfile.menuOpened
    }
}
