import QtQuick
import QtQuick.Effects

/// Item capable of clipping content inside its border using Rectangle.
/// Used because Quickshel.ClippingRectangle can't be shared between multiple screens

Item {
    id: root
    antialiasing: true
    width: size
    height: size

    property real size: 100
    property real radius: 4
    property string source

    Image {
        id: img
        source: root.source
        fillMode: Image.PreserveAspectFit
        visible: false
        asynchronous: true
        smooth: true
        mipmap: true
        retainWhileLoading: true

        anchors.fill: parent
        sourceSize.width: root.size
        sourceSize.height: root.size

        onStatusChanged: {
            root.width = root.size;
            root.height = root.size;

            if (img.status === Image.Ready && img.paintedWidth && img.paintedHeight) {
                root.width = img.paintedWidth;
                root.height = img.paintedHeight;
            }
        }
    }

    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle {
            anchors.fill: parent
            radius: root.radius
            color: "black"
        }
    }

    MultiEffect {
        source: img
        anchors.fill: parent
        maskEnabled: true
        maskSource: mask
    }
}
