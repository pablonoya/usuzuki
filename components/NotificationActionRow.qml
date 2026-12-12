import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import qs.theme

RowLayout {
    id: root
    property var actions
    property int minActions: 0
    signal invoked

    spacing: 4
    visible: (root.actions?.length ?? 0) > root.minActions

    Repeater {
        model: root.actions

        Button {
            id: actionButton
            required property var modelData

            contentItem: Text {
                text: actionButton.modelData.text
                color: Theme.blue
                horizontalAlignment: Text.AlignHCenter
                font.family: Theme.font.family + " Medium"
                font.pixelSize: 14
            }
            background: Rectangle {
                width: actionButton.contentItem.width + 16
                color: actionButton.down ? Theme.focus : "transparent"
                radius: 8
            }
            onClicked: {
                actionButton.modelData?.invoke()
                root.invoked()
            }
        }
    }
}
