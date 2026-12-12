pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Hyprland
import Quickshell.Widgets

import qs.theme
import qs.utils

IconImage {
    id: icon
    required property HyprlandToplevel modelData

    source: IconUtils.getPath(modelData?.lastIpcObject.class)
    implicitSize: 20
    asynchronous: true

    layer.enabled: true
    layer.effect: MultiEffect {
        saturation: icon.modelData?.activated ? 0 : -0.3
        colorization: Number(!icon.modelData?.activated)
        colorizationColor: icon.modelData?.urgent ? Theme.yellow : Theme.accent
        brightness: icon.modelData?.activated ? 0 : 0.18
    }
}
