pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import qs.theme
import qs.utils

WrapperRectangle {
    id: wordClock
    margin: 44
    radius: 16
    color: Theme.background
    border.width: 2
    border.color: accent

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property color accent: ColorUtils.colorByHour(clock.date.getHours())

    readonly property list<string> grid: [
        'I','T','L','I','S','A','S','A','M','P','M',
        'A','I','Q','U','A','R','T','E','R','D','C',
        'T','W','E','N','T','Y','F','I','V','E','X',
        'H','A','L','F','S','T','E','N','G','T','O',
        'P','A','S','T','F','R','U','N','I','N','E',
        'O','N','E','S','I','X','T','H','R','E','E',
        'F','O','U','R','F','I','V','E','T','W','O',
        'E','I','G','H','T','E','L','E','V','E','N',
        'S','E','V','E','N','T','W','E','L','V','E',
        'T','E','N','S','E','O','C','L','O','C','K'
    ]

    readonly property var words: ({
        "it": [0, 1],
        "is": [3, 4],
        "am": [7, 8],
        "pm": [9, 10],
        "a": [11],
        "quarter": [13, 14, 15, 16, 17, 18, 19],
        "twenty": [22, 23, 24, 25, 26, 27],
        "five": [28, 29, 30, 31],
        "half": [33, 34, 35, 36],
        "ten": [38, 39, 40],
        "to": [42, 43],
        "past": [44, 45, 46, 47],
        "nine": [51, 52, 53, 54],
        "one": [55, 56, 57],
        "six": [58, 59, 60],
        "three": [61, 62, 63, 64, 65],
        "four": [66, 67, 68, 69],
        "five_h": [70, 71, 72, 73],
        "two": [74, 75, 76],
        "eight": [77, 78, 79, 80, 81],
        "eleven": [82, 83, 84, 85, 86, 87],
        "seven": [88, 89, 90, 91, 92],
        "twelve": [93, 94, 95, 96, 97, 98],
        "ten_h": [99, 100, 101],
        "oclock": [104, 105, 106, 107, 108, 109]
    })

    readonly property var hourWords: [
        words.twelve,
        words.one,
        words.two,
        words.three,
        words.four,
        words.five,
        words.six,
        words.seven,
        words.eight,
        words.nine,
        words.ten_h,
        words.eleven
    ]

    function wordIndices(name: string): list<int> {
        return words[name] ?? []
    }

    readonly property var highlighted: {
        const h = clock.date.getHours()
        const min = clock.date.getMinutes()
        const positions = [].concat(wordIndices("it"), wordIndices("is"))

        if ((min >= 0 && min <= 2) || (min >= 58 && min <= 59))
            positions.push(...wordIndices("oclock"))
        else if ((min >= 3 && min <= 7) || (min >= 53 && min <= 57))
            positions.push(...wordIndices("five"))
        else if ((min >= 8 && min <= 12) || (min >= 48 && min <= 52))
            positions.push(...wordIndices("ten"))
        else if ((min >= 13 && min <= 17) || (min >= 43 && min <= 47))
            positions.push(...wordIndices("a"), ...wordIndices("quarter"))
        else if ((min >= 18 && min <= 22) || (min >= 38 && min <= 42))
            positions.push(...wordIndices("twenty"))
        else if ((min >= 23 && min <= 27) || (min >= 33 && min <= 37))
            positions.push(...wordIndices("twenty"), ...wordIndices("five"))
        else if (min >= 28 && min <= 32)
            positions.push(...wordIndices("half"))

        if (min >= 3 && min <= 32)
            positions.push(...wordIndices("past"))
        else if (min >= 33 && min <= 57)
            positions.push(...wordIndices("to"))

        const hh = ((min >= 0 && min <= 30) ? h : h + 1) % 12
        positions.push(...hourWords[hh])

        if (h < 12)
            positions.push(...wordIndices("am"))
        else
            positions.push(...wordIndices("pm"))

        const set = {}
        for (let i = 0; i < positions.length; i++)
            set[positions[i]] = true
        return set
    }

    ColumnLayout {
        id: container
        spacing: 32

        Grid {
            id: grid
            columns: 11
            spacing: 12
            columnSpacing: 16
            horizontalItemAlignment: Qt.AlignHCenter

            Repeater {
                model: wordClock.grid

                Text {
                    required property int index
                    required property var modelData

                    text: modelData
                    color: wordClock.highlighted[index] ? wordClock.accent : Theme.focus
                    horizontalAlignment: Qt.AlignHCenter
                    font {
                        family: font.family
                        pixelSize: 20
                        bold: true
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 500
                        }
                    }
                }
            }
        }

        Text {
            text: "\u{e897}"
            color: Theme.foreground
            font.family: "Material Symbols Outlined"
            font.pixelSize: 24

            Layout.alignment: Qt.AlignHCenter
        }
    }
}
