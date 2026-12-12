pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias events: cache.events

    FileView {
        id: cacheFile
        path: Quickshell.cachePath("gcalendar.json")
        blockLoading: true
        printErrors: false // missing until the first fetch

        JsonAdapter {
            id: cache
            property var events: ({})
        }
    }

    Process {
        id: getEvents
        running: true
        command: ["gcalendar", "--output", "json"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.events = JSON.parse(this.text).reduce((acc, event) => {
                    if (!acc[event.start_date])
                        acc[event.start_date] = [];
                    acc[event.start_date].push(event);
                    return acc;
                }, {});
                cacheFile.writeAdapter();
            }
        }
    }
}
