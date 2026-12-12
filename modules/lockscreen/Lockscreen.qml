pragma ComponentBehavior: Bound

import Quickshell.Wayland

import qs.state

WlSessionLock {
    id: lock
    locked: GlobalState.screenLocked

    LockSurface {
        lock: lock
    }
}
