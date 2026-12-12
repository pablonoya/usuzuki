import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

import qs.services
import qs.state
import qs.theme
import qs.utils

PanelWindow {
    id: osd

    anchors.top: true
    margins.top: 8
    implicitWidth: 500
    color: "transparent"
    exclusiveZone: 0
    aboveWindows: true

    WlrLayershell.layer: WlrLayer.Overlay
    screen: Quickshell.screens.filter(s => s.name == Hyprland.focusedWorkspace?.monitor?.name)[0] || null

    property bool open: false

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    property PwNode sink: Pipewire.defaultAudioSink
    property PwNode source: Pipewire.defaultAudioSource

    function showAlert({
        color,
        icon,
        value,
        message = ""
    }) {
        popup.bg = color;
        popup.icon = icon;
        popup.value = value;
        popup.message = message;

        osd.open = true;
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        interval: 1600
        onTriggered: osd.open = false
    }

    mask: Region {
        item: popup
    }

    PopupSlider {
        id: popup
    }

    Connections {
        target: osd.sink?.audio || null

        function onVolumeChanged() {
            const value = osd.sink.audio.volume * 100;
            osd.showAlert({
                color: Theme.blue,
                icon: IconUtils.volumeIcon(value, osd.sink.audio.muted),
                value
            });
        }

        function onMutedChanged() {
            const value = osd.sink.audio.volume * 100;
            osd.showAlert({
                color: osd.sink.audio.muted ? Theme.focus : Theme.blue,
                icon: IconUtils.volumeIcon(value, osd.sink.audio.muted),
                value
            });
        }
    }

    Connections {
        target: osd.source?.audio || null

        function onVolumeChanged() {
            const value = osd.source.audio.volume * 100;
            osd.showAlert({
                color: Theme.green,
                icon: osd.source.audio.muted ? "\u{e02b}" : "\u{e029}",
                value
            });
        }

        function onMutedChanged() {
            const value = osd.source.audio.volume * 100;
            osd.showAlert({
                color: osd.source.audio.muted ? Theme.focus : Theme.green,
                icon: osd.source.audio.muted ? "\u{e02b}" : "\u{e029}",
                value
            });
        }
    }

    Connections {
        target: BrightnessService
        function onCurrentChanged() {
            const value = BrightnessService.current;
            osd.showAlert({
                color: Theme.moon,
                icon: IconUtils.brightnessIcon(value),
                value
            });
        }
    }

    Connections {
        target: GlobalState
        function onDoNotDisturbChanged() {
            osd.showAlert({
                color: Theme.magenta,
                icon: GlobalState.doNotDisturb ? "\u{e7f6}" : "\u{e7f4}",
                value: null,
                message: GlobalState.doNotDisturb ? "DND On" : "DND Off"
            });
        }
    }
}
