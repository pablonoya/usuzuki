//@ pragma UseQApplication

import QtQuick
import Quickshell

import qs.modules.bar
import qs.modules.sidepanel
import qs.modules.lockscreen
import qs.modules.notifications
import qs.modules.osd

ShellRoot {
    Bar {}
    Lockscreen {}
    Sidepanel {}

    LazyLoader {
        id: osd
        loading: true
        OSD {}
    }

    LazyLoader {
        id: notifications
        loading: true
        NotificationsOverlay {}
    }
}
