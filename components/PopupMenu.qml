import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.theme

Rectangle {
    id: root
    default property alias content: column.data

    property int padding: 8
    property int itemSpacing: 2

    implicitHeight: column.implicitHeight + padding

    color: Theme.black
    radius: 8
    border.color: Theme.focus
    border.width: 2
    clip: true
    transformOrigin: Item.Top

    readonly property bool windowVisible: QsWindow.window?.visible ?? false
    onWindowVisibleChanged: if (windowVisible)
        openAnimation.restart()

    ParallelAnimation {
        id: openAnimation

        NumberAnimation {
            target: root
            property: "scale"
            from: 0.6
            to: 1
            duration: 100
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "opacity"
            from: 0.1
            to: 1
            duration: 100
        }
    }

    ColumnLayout {
        id: column
        width: root.width - root.padding
        anchors.centerIn: parent
        spacing: root.itemSpacing
    }
}
