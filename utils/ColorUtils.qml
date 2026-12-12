pragma Singleton

import Quickshell
import qs.theme

Singleton {
    function colorByHour(hour) {
        if (hour == 18)
            return Theme.chibimoon;
        if (hour >= 0 && hour < 5)
            return Theme.magenta;
        if (hour >= 5 && hour < 8)
            return Theme.chibimoon;
        if (hour >= 12 && hour < 16)
            return Theme.moon;
        if (hour >= 8 && hour < 18)
            return Theme.yellow;
        if (hour >= 19 && hour < 24)
            return Theme.blue;
        return Theme.red
    }
}
