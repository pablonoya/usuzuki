import QtQuick
import QtQuick.Layouts

import qs.theme

RowLayout {
    id: detail
    required property var modelData
    spacing: 8

    Rectangle {
        color: detail.modelData.calendar_color
        radius: 2

        Layout.fillHeight: true
        Layout.preferredWidth: 4
        Layout.topMargin: 3
        Layout.bottomMargin: 4
    }

    ColumnLayout {
        spacing: 0

        Text {
            text: detail.modelData.summary
            color: Theme.foreground
            font.family: Theme.font.family + " Medium"
            wrapMode: Text.Wrap
            lineHeight: 0.9

            Layout.maximumWidth: 175
        }

        Text {
            text: `${detail.modelData.start_time} - ${detail.modelData.end_time}`
            color: Qt.color(detail.modelData.calendar_color).lighter(1.3)
            font: Theme.font
        }
    }
}
