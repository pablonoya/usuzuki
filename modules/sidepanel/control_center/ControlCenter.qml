import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

import qs.theme
import qs.state

import qs.modules.sidepanel.control_center.controls
import qs.modules.sidepanel.control_center.monitors

WrapperRectangle {
    id: root
    clip: true
    margin: 12
    topMargin: 8
    bottomMargin: 8
    implicitWidth: 320
    color: Theme.background
    radius: 16
    border.color: Theme.focus
    border.width: 2
    height: column.implicitHeight + 28

    x: GlobalState.panelVisible ? 0 : width + 4

    Component {
        id: controlsBoxComponent
        ControlsBox {}
    }

    Component {
        id: hardwareMonitorsComponent
        HardwareMonitors {}
    }

    property var pageComponents: [controlsBoxComponent, hardwareMonitorsComponent,]

    ColumnLayout {
        id: column
        spacing: 8

        ControlCenterHeader {}

        Loader {
            id: loader
            asynchronous: true
            sourceComponent: root.pageComponents[GlobalState.controlCenterIndex]

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignTop
        }
    }

    Behavior on x {
        NumberAnimation {
            duration: 200
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on height {
        NumberAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }
}
