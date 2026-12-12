pragma Singleton

import Quickshell

Singleton {
    function getPath(clientClass: string): string {
        return Quickshell.iconPath(clientClass, true) || Quickshell.iconPath(clientClass.toLocaleLowerCase(), true) || Quickshell.iconPath(DesktopEntries.heuristicLookup(clientClass)?.icon, true);
    }

    function brightnessIcon(value) {
        if (value == 0)
            return "\u{f7e8}";

        if (value >= 25 && value < 50)
            return "\u{e3a9}";
        else if (value >= 50 && value < 75)
            return "\u{e1ae}";
        else if (value >= 75)
            return "\u{e1ac}";
        else
            return "\u{e1ad}";
    }

    function volumeIcon(value, muted) {
        if (muted)
            return "\u{e04f}";
        if (value >= 5 && value < 50)
            return "\u{e04d}";
        if (value >= 50)
            return "\u{e050}";
        return "\u{e04e}";
    }
}
