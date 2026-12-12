import QtQuick

Item {
    id: root
    property color background
    property bool running: true
    property alias text: scrollText.text
    property alias foreground: scrollText.color
    property alias font: scrollText.font

    clip: true
    width: scrollText.contentWidth
    height: scrollText.contentHeight

    Rectangle {
        z: 10
        width: 8
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        visible: scrollText.contentWidth > root.width && scrollText.x < 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0.0
                color: root.background
                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
            GradientStop {
                position: 1.0
                color: "transparent"
            }
        }
    }

    Rectangle {
        z: 10
        width: 8
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        visible: scrollText.contentWidth > root.width && scrollText.x > root.width - scrollText.contentWidth
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0.0
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: root.background
                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
        }
    }

    Text {
        id: scrollText
        anchors.verticalCenter: parent.verticalCenter

        SequentialAnimation on x {
            id: scrollAnimation
            running: root.running && root.width < scrollText.contentWidth
            loops: Animation.Infinite

            PauseAnimation {
                duration: 2500
            }
            NumberAnimation {
                from: 0
                to: root.width - scrollText.contentWidth
                duration: Math.max(scrollText.contentWidth - root.width, 0) * 40
            }
            PauseAnimation {
                duration: 2000
            }
            NumberAnimation {
                to: 0
                duration: Math.max(scrollText.contentWidth - root.width, 0) * 30
            }
        }

        onTextChanged: {
            scrollText.x = 0;
            root.implicitWidth = scrollText.contentWidth
        }
    }
}
