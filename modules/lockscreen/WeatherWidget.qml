pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.components
import qs.services
import qs.theme

WrapperRectangle {
    id: root
    visible: WeatherService.hasKey
    margin: 12
    radius: 12
    color: Theme.background
    border.width: 2
    border.color: tempColor(WeatherService.temp)

    readonly property var iconMap: ({
        "01d": "\ue81a", "01n": "\uf159",
        "02d": "\uf172", "02n": "\uf174",
        "03d": "\uf172", "03n": "\uf174",
        "04d": "\uf172", "04n": "\uf174",
        "09d": "\uf176", "09n": "\uf176",
        "10d": "\uf176", "10n": "\uf176",
        "11d": "\uf61e", "11n": "\uf61e",
        "13d": "\ue810", "13n": "\ue810",
        "50d": "\ue818", "50n": "\ue818"
    })

    function tempColor(temp): color {
        if (temp > 27)
            return Theme.red
        if (temp > 23)
            return Theme.yellow
        if (temp < 10)
            return Theme.blue
        return Theme.moon
    }

    readonly property color humidityColor: {
        if (WeatherService.humidity > 60)
            return Theme.blue
        if (WeatherService.humidity > 27)
            return Theme.cyan
        return Theme.uranus
    }

    readonly property color windColor: {
        if (WeatherService.windSpeed > 13.8)
            return Theme.red
        if (WeatherService.windSpeed > 10.7)
            return Theme.magenta
        if (WeatherService.windSpeed > 7.9)
            return Theme.blue
        if (WeatherService.windSpeed > 3.3)
            return Theme.cyan
        return Theme.green
    }

    RowLayout {
        spacing: 12

        ColumnLayout {
            spacing: 4

            RowLayout {
                spacing: 4

                Text {
                    textFormat: Text.RichText
                    text: `${WeatherService.temp}<font color="${root.tempColor(WeatherService.temp)}">°</font>`
                    color: Theme.foreground
                    font.family: Theme.font.family
                    font.pixelSize: 28
                    font.bold: true
                }

                Text {
                    text: root.iconMap[WeatherService.icon] ?? "\ue2c1"
                    color: root.tempColor(WeatherService.temp)
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 28
                }
            }

            Text {
                textFormat: Text.RichText
                text: `Feels like ${WeatherService.feelsLike}<font color="${root.tempColor(WeatherService.feelsLike)}">°</font>`
                color: Theme.foreground
                font.family: Theme.font.family
                font.pixelSize: 14
            }
        }

        ColumnLayout {
            spacing: 2

            Layout.fillWidth: true

            RowLayout {
                Text {
                    text: WeatherService.description
                    color: Theme.foreground
                    font.family: Theme.font.family
                    font.pixelSize: 16

                    Layout.fillWidth: true
                }

                MaterialIconButton {
                    text: "\ue5d5"
                    padding: 0
                    foreground: Theme.foreground.darker(1.3)
                    hoverForegroundColor: Theme.foreground
                    onClicked: WeatherService.fetch()

                    Layout.alignment: Qt.AlignRight
                }
            }

            RowLayout {
                spacing: 4

                Text {
                    text: "\uf164"
                    color: Theme.foreground
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 14
                }

                Text {
                    textFormat: Text.RichText
                    text: `${WeatherService.humidity}<font color="${root.humidityColor}">%</font>`
                    color: Theme.foreground
                    font.family: Theme.font.family
                }

                Text {
                    text: "•"
                    color: Theme.foreground
                    font.family: Theme.font.family
                }

                Text {
                    text: "\uefd8"
                    color: Theme.foreground
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 14
                }

                Text {
                    textFormat: Text.RichText
                    text: `${WeatherService.windSpeed}<font color="${root.windColor}">m/s</font>`
                    color: Theme.foreground
                    font.family: Theme.font.family
                }
            }

            RowLayout {
                spacing: 4

                Text {
                    text: "\ue0c8"
                    color: Theme.foreground
                    font.family: "Material Symbols Outlined"
                    font.pixelSize: 14
                }

                Text {
                    text: `${WeatherService.city}, ${WeatherService.country}`
                    color: Theme.foreground
                    font.family: Theme.font.family
                    font.pixelSize: 14
                }
            }
        }
    }
}
