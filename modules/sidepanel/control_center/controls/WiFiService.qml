pragma Singleton

import Quickshell
import Quickshell.Networking

Singleton {
    property WifiDevice device: Networking.devices?.values.filter(d => d.type == DeviceType.Wifi)[0] || null
    property string name: device?.networks?.values[1]?.name || "Wi-Fi"
    property int state: device?.state || ConnectionState.Disconnected

    function toggle() {
        Networking.wifiEnabled = !Networking.wifiEnabled
    }
}
