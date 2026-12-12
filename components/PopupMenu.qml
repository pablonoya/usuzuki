import QtQuick
import QtQuick.Layouts

import qs.theme

/// Black rounded surface every popup menu in the shell draws itself with.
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

    ColumnLayout {
        id: column
        width: root.width - root.padding
        anchors.centerIn: parent
        spacing: root.itemSpacing
    }
}
