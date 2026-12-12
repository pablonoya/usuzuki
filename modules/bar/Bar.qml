import Quickshell
import QtQuick
import QtQuick.Layouts

import qs.modules.bar.workspaces

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData
        implicitHeight: 28
        color: "transparent"

        anchors {
            top: true
            left: true
            right: true
        }

        margins {
            top: 4
            left: 4
            right: 4
        }

        Item {
            id: container
            anchors {
                fill: parent
                leftMargin: 4
                rightMargin: 4
            }

            RowLayout {
                spacing: 8
                width: Math.min(implicitWidth, workspaces.x - 8)
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                }

                PrivacyDots {}
                ActiveClientTitle {
                    Layout.fillWidth: true
                }
            }

            Workspaces {
                id: workspaces
                anchors.centerIn: parent
            }

            RowLayout {
                spacing: 8
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }

                Mediabar {}
                Systemtray {}
                DatetimePill {}
                PowerMenu {}
            }
        }
    }
}
