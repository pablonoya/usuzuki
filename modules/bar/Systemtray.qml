import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

import qs.theme

WrapperRectangle {
    id: systray
    leftMargin: 8
    rightMargin: 8
    implicitHeight: 28
    radius: height / 2
    color: Theme.background
    border.width: 2
    border.color: Theme.focus

    RowLayout {
        id: row
        spacing: 1

        Repeater {
            model: SystemTray.items

            Rectangle {
                id: item
                required property var modelData
                width: systrayItem.width + 8
                height: 24
                radius: 4
                color: Theme.background

                Layout.alignment: Qt.AlignVCenter

                IconImage {
                    id: systrayItem
                    source: modelData.icon
                    implicitSize: 22
                    implicitWidth: 24
                    anchors.centerIn: parent
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true

                    QsMenuAnchor {
                        id: menuAnchor
                        menu: item.modelData.menu
                        anchor {
                            window: systrayItem.QsWindow.window
                            adjustment: PopupAdjustment.Flip
                            onAnchoring: {
                                menuAnchor.anchor.rect = systrayItem.QsWindow.window.contentItem.mapFromItem(systrayItem, 0, systrayItem.height, systrayItem.width, systrayItem.height);
                            }
                        }
                    }

                    onClicked: event => {
                        if (event.button == Qt.LeftButton) {
                            item.modelData.activate();
                        } else if (event.button == Qt.MiddleButton) {
                            item.modelData.secondaryActivate();
                        } else if (event.button == Qt.RightButton) {
                            menuAnchor.open();
                        }
                    }

                    onHoveredChanged: {
                        item.color = containsMouse ? Theme.focus : Theme.background;
                    }
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 100
                    }
                }
            }
        }

        Battery {}
    }
}
