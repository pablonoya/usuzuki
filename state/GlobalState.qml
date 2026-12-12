pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool panelVisible: false
    property int controlCenterIndex: 0
    property bool doNotDisturb: false
    property bool screenLocked: false

    IpcHandler {
        target: "sidepanel"
        function toggle(): void {
            root.panelVisible = !root.panelVisible
        }
    }

    IpcHandler {
        target: "lock"
        function toggle(): void {
            root.screenLocked = !root.screenLocked
        }
        function activate(): void {
            root.screenLocked = true
        }
        function deactivate(): void {
            root.screenLocked = false
        }
        function isLocked(): bool {
            return root.screenLocked
        }
    }

    IpcHandler {
        target: "dnd"
        function toggle(): void {
            root.doNotDisturb = !root.doNotDisturb
        }
    }
}
