import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root
    required property var modelData
    width: 40
    height: 40
    visible: Boolean(root.modelData?.appIcon || root.modelData?.image)

    RoundedImage {
        source: root.modelData?.image || Quickshell.iconPath(root.modelData?.appIcon, true)
        size: 36
        radius: 8
    }

    IconImage {
        visible: Boolean(root.modelData?.image)
        source: Quickshell.iconPath(root.modelData?.appIcon, true)
        implicitSize: 16
        anchors.bottom: parent.bottom
        anchors.right: parent.right
    }
}
