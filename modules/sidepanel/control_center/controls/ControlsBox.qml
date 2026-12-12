import QtQuick
import QtQuick.Layouts

ColumnLayout {
    spacing: 8
    implicitWidth: 200

    GridLayout {
        columns: 2
        columnSpacing: 8
        rowSpacing: 4
        uniformCellWidths: true

        Layout.alignment: Qt.AlignTop

        WiFi {}
        BluetoothButton {
            id: bluetooth
        }
        BluetoothDetail {
            Layout.fillWidth: true
            Layout.columnSpan: 2
        }

        AsusctlProfile {
            id: asusctlProfile
        }
        NightLight {}
        AsusctlDetail {
            Layout.fillWidth: true
            Layout.columnSpan: 2
        }
    }

    BrightnessSlider {
        id: brightnessSlider
    }

    AudioSliders {
        id: audioSliders
    }
}
