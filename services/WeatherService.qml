pragma ComponentBehavior: Bound
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property alias temp: cache.temp
    property alias icon: cache.icon
    property alias feelsLike: cache.feelsLike
    property alias description: cache.description
    property alias humidity: cache.humidity
    property alias windSpeed: cache.windSpeed
    property alias city: cache.city
    property alias country: cache.country

    // cachePath survives reloads and reboots, unlike /tmp
    FileView {
        id: cacheFile
        path: Quickshell.cachePath("weather.json")
        blockLoading: true
        printErrors: false // missing until the first fetch

        JsonAdapter {
            id: cache
            property string temp: "--"
            property string icon: ""
            property string feelsLike: "--"
            property string description: "--"
            property string humidity: "--"
            property string windSpeed: "--"
            property string city: "--"
            property string country: "--"
        }
    }

    FileView {
        path: Qt.resolvedUrl("../secrets.json")
        watchChanges: true
        onFileChanged: reload()
        // loads async, so this is also the startup fetch
        onLoaded: root.fetch()

        JsonAdapter {
            id: secrets
            property string owmAPIKey
            property string latitude
            property string longitude
        }
    }

    function fetch() {
        if (!secrets.owmAPIKey) return
        console.log("Fetching weather")
        fetchProc.running = true
    }

    readonly property bool hasKey: secrets.owmAPIKey

    readonly property var descMap: ({
        "overcast clouds": "Cloudy",
        "broken clouds": "Mostly cloudy",
        "scattered clouds": "Partly cloudy"
    })


    readonly property string url: (
        "https://api.openweathermap.org/data/2.5/weather"
        + `?appid=${secrets.owmAPIKey}`
        + `&lat=${secrets.latitude}`
        + `&lon=${secrets.longitude}`
        + "&units=metric"
        + "&lang=en"
    )

    Process {
        id: fetchProc
        command: ["curl", "-s", "-m", "7", root.url]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const res = JSON.parse(text)

                    root.temp = Math.round(res.main.temp)
                    root.icon = res.weather[0].icon
                    root.feelsLike = Math.round(res.main.feels_like)
                    root.humidity = res.main.humidity
                    root.windSpeed = res.wind.speed
                    root.city = res.name
                    root.country = res.sys.country

                    const desc = res.weather[0].description
                    root.description = root.descMap[desc] ?? desc.replace(/^./, c => c.toUpperCase())
                    cacheFile.writeAdapter()
                } catch (e) {
                    console.warn("Weather fetch failed:", e)
                }
            }
        }
    }

    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: root.fetch()
    }
}
