pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.Pam
import Quickshell.Wayland

import qs.modules.bar
import qs.state
import qs.theme

WlSessionLockSurface {
    id: root
    color: Theme.black

    required property WlSessionLock lock
    property int pamState: 0
    property string lockMessage
    property string pendingPassword

    function startAuth(password: string): void {
        if (pam.active || pamState === 2) return
        pendingPassword = password
        pam.start()
    }

    function clearTransientState(): void {
        if (pamState !== 2) pamState = 0
    }

    PamContext {
        id: pam
        config: "login"

        onMessageChanged: {
            if (message.startsWith("The account is locked"))
                root.lockMessage = message
            else if (root.lockMessage && message.endsWith(" left to unlock)"))
                root.lockMessage += "\n" + message
        }

        onResponseRequiredChanged: {
            if (responseRequired)
                pam.respond(root.pendingPassword)
        }

        onCompleted: res => {
            if (res === PamResult.Success) {
                fadeOutAnim.start()
                return
            }
            root.clearTransientState()
            if (res === PamResult.Error)
                root.pamState = 1
            else if (res === PamResult.MaxTries)
                root.pamState = 2
            else if (res === PamResult.Failed)
                root.pamState = 3
            passwordField.clear()
            passwordField.forceActiveFocus()
            shakeAnim.start()
            stateReset.restart()
        }

        onError: error => {
            console.error(`lockscreen: pam error ${error}`)
            passwordContainer.border.color = Theme.red
            root.pamState = 1
            root.lockMessage = `${error}`

            passwordField.clear()
            passwordField.forceActiveFocus()
            shakeAnim.start()
            stateReset.restart()
        }
    }

    Timer {
        id: stateReset
        interval: 4000
        onTriggered: {
            if (root.pamState !== 2)
                root.pamState = 0
        }
    }

    Item {
        id: content
        opacity: 0
        anchors.fill: parent

        ScreencopyView {
            id: screencopy
            anchors.fill: parent
            captureSource: root.screen

            layer.enabled: true
            layer.textureSize: Qt.size(screencopy.width / 8, screencopy.height / 8)
            layer.smooth: true
            opacity: 0
        }

        MultiEffect {
            anchors.fill: parent
            source: screencopy

            blurEnabled: true
            blur: parent.opacity
            blurMax: 64
            brightness: -0.1
            saturation: -0.3
        }


        NumberAnimation {
            id: fadeInAnim
            target: content
            property: "opacity"
            to: 1
            duration: 400
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            id: fadeOutAnim
            target: content
            property: "opacity"
            to: 0
            duration: 200
            easing.type: Easing.InCubic
            onFinished: GlobalState.screenLocked = false
        }

        MouseArea {
            anchors.fill: parent
            onClicked: passwordField.forceActiveFocus()
        }

        RowLayout {
            anchors.centerIn: parent
            spacing: 20

            WordClock {
                Layout.fillHeight: true
            }

            ColumnLayout {
                spacing: 16

                Layout.alignment: Qt.AlignTop

                RowLayout {
                    spacing: 8
                    PowerButtons {}

                    Rectangle {
                        implicitWidth: 44
                        implicitHeight: 36
                        radius: 8
                        color: Theme.background
                        border.width: 2
                        border.color: Theme.focus

                        Battery {
                            id: battery
                            anchors.centerIn: parent
                        }
                    }
                }

                WeatherWidget {
                    Layout.fillWidth: true
                }

                MediaLock {
                    Layout.fillWidth: true
                }
            }
        }

        Column {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 96
            spacing: 12

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.pamState !== 0
                text: root.pamState === 2 ?
                    "Too many failed attempts" : "Incorrect password, try again"
                color: Theme.red
                font.family: Theme.font.family
                font.pixelSize: 13
            }

            Rectangle {
                id: passwordContainer
                width: 300
                height: 40
                radius: 8
                color: Theme.focus
                border.width: 2
                border.color: passwordField.activeFocus ? Theme.accent : Theme.focus

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "\u{e898}"
                        color: passwordField.activeFocus ? Theme.accent : Theme.foreground
                        opacity: passwordField.activeFocus ? 1 : 0.5
                        font.family: "Material Symbols Outlined"
                        font.pixelSize: 18
                    }

                    TextInput {
                        id: passwordField
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        echoMode: TextInput.Password
                        passwordMaskDelay: 400
                        color: Theme.foreground
                        selectionColor: Theme.moon
                        selectedTextColor: Theme.black
                        font.family: Theme.font.family + " Medium"
                        font.pixelSize: 14
                        focus: true
                        clip: true
                        onAccepted: root.startAuth(text)

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !passwordField.text && !passwordField.activeFocus
                            text: "Password"
                            color: Qt.alpha(Theme.foreground, 0.3)
                            font: passwordField.font
                        }
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.lockMessage.length > 0
                text: root.lockMessage
                color: Theme.red
                font.family: Theme.font.family
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                width: 300
            }
        }

        Component.onCompleted: {
            passwordField.forceActiveFocus()
            fadeInAnim.start()
        }
    }

    SequentialAnimation {
        id: shakeAnim

        NumberAnimation {
            target: passwordContainer
            property: "x"
            from: 0
            to: -2;
            duration: 100
            easing.type: Easing.Linear
        }
        NumberAnimation {
            target: passwordContainer
            property: "x"
            from: -20
            to: 20
            duration: 100
            easing.type: Easing.InOutBounce
        }
        NumberAnimation {
            target: passwordContainer
            property: "x"
            from: 20
            to: 0
            duration: 100
            easing.type: Easing.Linear
        }
    }
}
