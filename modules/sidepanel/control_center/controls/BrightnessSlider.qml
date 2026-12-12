import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.services
import qs.theme
import qs.utils
import qs.components

WrapperRectangle {
    margin: 8
    color: Theme.black
    radius: 16

    ColumnLayout {
        Text {
            text: "Brightness"
            color: Theme.foreground
            font: Theme.font
        }

        RowLayout {
            spacing: 12

            MaterialIconButton {
                padding: 2
                text: IconUtils.brightnessIcon(BrightnessService.current)
                pixelSize: 18
                backgroundColor: Theme.black
                rotation: {
                    if (BrightnessService.current == 0)
                        return 0;
                    if (BrightnessService.current < 25)
                        return 90;
                    if (BrightnessService.current >= 25 && BrightnessService.current < 75)
                        return 180;
                    return 270;
                }
                onClicked: {
                    if (BrightnessService.current < 25)
                        BrightnessService.set("25%");
                    else if (BrightnessService.current >= 25 && BrightnessService.current < 50)
                        BrightnessService.set("50%");
                    else if (BrightnessService.current >= 50 && BrightnessService.current < 75)
                        BrightnessService.set("75%");
                    else if (BrightnessService.current >= 75 && BrightnessService.current < 100)
                        BrightnessService.set("100%");
                    else
                        BrightnessService.set("0");
                }
                Behavior on rotation {
                    NumberAnimation {
                        duration: 100
                    }
                }
            }

            FlatSlider {
                id: slider
                implicitWidth: 200
                bg: Theme.moon
                value: BrightnessService.current
                onMoved: BrightnessService.set(value + "%")
                onWheel: event => {
                    if (event.angleDelta.y > 5)
                        BrightnessService.set("+5%");
                    else if (event.angleDelta.y < 5)
                        BrightnessService.set("5%-");
                    else
                        return;
                }
            }

            Text {
                text: Math.floor(slider.value) + "%"
                horizontalAlignment: Text.AlignRight
                color: Theme.foreground
                font: Theme.font

                Layout.preferredWidth: 28
            }
        }
    }
}
