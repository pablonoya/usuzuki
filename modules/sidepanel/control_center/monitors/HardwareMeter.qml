import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

import qs.theme

ColumnLayout {
    id: root
    spacing: 8

    property alias label: label.text
    property alias formattedValue: formattedValue.text
    property alias icon: icon.text
    property alias from: control.from
    property alias to: control.to
    property alias value: control.value
    property color background
    property Gradient gradient

    RowLayout {
        Text {
            id: label
            color: Theme.foreground
            font {
                family: Theme.font.family + " Medium"
                pixelSize: 14
            }

            Layout.fillWidth: true
        }

        Text {
            id: formattedValue
            text: root.formattedValue
            color: Theme.foreground
            horizontalAlignment: Text.AlignRight
            font {
                family: Theme.font.family + " Medium"
                pixelSize: 14
            }
        }
    }

    RowLayout {
        spacing: 8

        Text {
            id: icon
            renderType: Text.NativeRendering
            color: Theme.foreground
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
        }

        ProgressBar {
            id: control
            implicitHeight: 20
            padding: 2

            Layout.fillWidth: true

            background: Rectangle {
                implicitWidth: control.implicitWidth
                height: 20
                color: root.background.darker(2.8)
                radius: height / 2
                border.color: root.background
                border.width: 1
            }

            contentItem: Item {
                width: control.implicitWidth
                height: control.implicitHeight
                z: 10

                Item {
                    id: mask
                    anchors.verticalCenter: parent.verticalCenter
                    width: control.width * control.visualPosition
                    height: parent.height - 2
                    clip: true
                    x: 1

                    Rectangle {
                        id: background
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !control.indeterminate
                        width: control.width - 6
                        height: parent.height
                        radius: height / 2
                        gradient: root.gradient
                    }

                    Behavior on width {
                        NumberAnimation {
                            duration: 400
                            easing.type: Easing.InOutQuad
                        }
                    }
                }
            }

            Rectangle {
                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                    rightMargin: 8
                }
                width: 4
                height: width
                radius: width / 2
                color: root.background
            }
        }
    }
}
