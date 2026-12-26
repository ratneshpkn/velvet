import QtQuick
import QtQuick.Controls
import QtQuick.Effects

Rectangle {
    id: root
    color: tokenBg
    width: 1920
    height: 1080

    // Tokens are filled from theme/tokens.toml at build time.
    readonly property color tokenBg: "@bg@"
    readonly property color tokenText: "@text@"
    readonly property color tokenAccent: "@accent@"
    readonly property color tokenAccentHover: "@accent_hover@"
    readonly property color tokenAccentMid: "@accent_mid@"
    readonly property color tokenAccentMidHover: "@accent_mid_hover@"
    readonly property color tokenAccentAlt: "@accent_alt@"
    readonly property color tokenAccentAltHover: "@accent_alt_hover@"
    readonly property color tokenAccentMuted: "@accent_muted@"
    readonly property color tokenOnAccent: "@on_accent@"
    readonly property color tokenError: "@error@"
    readonly property color tokenUrgent: "@urgent@"

    function withAlpha(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    property string targetUser: {
        if (userModel.lastUser && userModel.lastUser.length > 0)
            return userModel.lastUser;
        if (userModel.count > 0)
            return userModel.data(userModel.index(0, 0), Qt.UserRole + 1);
        return "";
    }
    property int sessionIndex: {
        if (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0)
            return sessionModel.lastIndex;
        return 0;
    }
    property string sessionName: {
        if (typeof sessionModel !== "undefined" && sessionModel.count > 0) {
            const idx = Math.max(0, root.sessionIndex);
            const name = sessionModel.data(sessionModel.index(idx, 0), Qt.DisplayRole);
            if (name && name.length > 0)
                return name;
        }
        return "Hyprland";
    }
    property int failCount: 0
    property bool authenticating: false

    // Full-bleed wallpaper background (plain token background when unset)
    Image {
        id: background
        anchors.fill: parent
        source: "file://@backgroundDir@/current.png"
        fillMode: Image.PreserveAspectCrop
        cache: true
        mipmap: true
        asynchronous: true
        smooth: true
    }

    // Very subtle scrim so left-aligned text stays crisp over any wallpaper
    Rectangle {
        anchors.fill: parent
        color: root.tokenBg
        opacity: background.status === Image.Ready ? 0.14 : 0.0
    }

    // Left-aligned frameless Velvet stack
    Column {
        id: mainStack
        width: 284
        x: Math.max(88, Math.round(parent.width * 0.13))
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -8
        spacing: 28

        // Date above oversized geometric sans clock: bold hour, thin minute
        Column {
            width: parent.width
            spacing: 4

            Text {
                id: dateLabel
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                font.family: "Plus Jakarta Sans"
                font.pixelSize: 18
                font.weight: Font.Light
                color: root.withAlpha(root.tokenText, 0.66)
                text: Qt.formatDateTime(new Date(), "dddd, MMMM d")
            }

            Row {
                id: clockRow
                spacing: 0

                Text {
                    id: hourLabel
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 96
                    font.weight: Font.Bold
                    font.letterSpacing: -2.5
                    color: root.tokenText
                    text: Qt.formatDateTime(new Date(), "HH")
                }

                Text {
                    id: colonLabel
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 96
                    font.weight: Font.Light
                    color: root.tokenAccentAlt
                    text: ":"
                }

                Text {
                    id: minuteLabel
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 96
                    font.weight: Font.Light
                    font.letterSpacing: -2.5
                    color: root.tokenAccentMuted
                    text: Qt.formatDateTime(new Date(), "mm")
                }
            }
        }

        // Translucent 8px inputs + alternate accent Login button
        Column {
            width: parent.width
            spacing: 12

            // Username field
            Rectangle {
                width: parent.width
                height: 52
                radius: 8
                color: root.withAlpha(root.tokenText, 0.07)
                border.width: 1
                border.color: userInput.activeFocus
                    ? root.withAlpha(root.tokenAccent, 0.65)
                    : root.withAlpha(root.tokenText, 0.12)

                Behavior on border.color { ColorAnimation { duration: 140 } }

                TextField {
                    id: userInput
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    text: root.targetUser
                    enabled: !root.authenticating
                    color: root.tokenText
                    selectionColor: root.withAlpha(root.tokenAccent, 0.45)
                    selectedTextColor: root.tokenText
                    placeholderText: "Username"
                    placeholderTextColor: root.withAlpha(root.tokenText, 0.40)
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    background: Item {}
                    onTextChanged: root.targetUser = text
                    onAccepted: passwordInput.forceActiveFocus()
                }
            }

            // Password field
            Rectangle {
                id: passwordBox
                width: parent.width
                height: 52
                radius: 8
                color: root.withAlpha(root.tokenText, 0.07)
                border.width: 1
                border.color: root.failCount > 0 && passwordInput.text.length === 0
                    ? root.tokenUrgent
                    : passwordInput.activeFocus
                        ? root.withAlpha(root.tokenAccent, 0.65)
                        : root.withAlpha(root.tokenText, 0.12)

                Behavior on border.color { ColorAnimation { duration: 140 } }

                TextField {
                    id: passwordInput
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    focus: true
                    enabled: !root.authenticating
                    echoMode: TextInput.Password
                    passwordCharacter: "\u2022"
                    color: root.tokenText
                    selectionColor: root.withAlpha(root.tokenAccent, 0.45)
                    selectedTextColor: root.tokenText
                    placeholderText: root.authenticating ? "Unlocking..." : "Password"
                    placeholderTextColor: root.withAlpha(root.tokenText, 0.40)
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    background: Item {}
                    onAccepted: root.attemptLogin()
                }
            }

            // alternate accent gradient Login CTA button
            Rectangle {
                id: loginBtn
                width: parent.width
                height: 52
                radius: 8
                opacity: root.authenticating ? 0.65 : (loginMouse.pressed ? 0.88 : 1.0)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: loginMouse.containsMouse ? root.tokenAccentHover : root.tokenAccent }
                    GradientStop { position: 0.55; color: loginMouse.containsMouse ? root.tokenAccentMidHover : root.tokenAccentMid }
                    GradientStop { position: 1.0; color: loginMouse.containsMouse ? root.tokenAccentAltHover : root.tokenAccentAlt }
                }

                Behavior on opacity { NumberAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    font.family: "Plus Jakarta Sans"
                    font.pixelSize: 15
                    font.weight: Font.SemiBold
                    font.letterSpacing: 0.3
                    color: root.tokenOnAccent
                    text: root.authenticating ? "Signing in..." : "Login"
                }

                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    enabled: !root.authenticating
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (!root.authenticating) root.attemptLogin()
                }
            }

            Text {
                id: failLabel
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: "Plus Jakarta Sans"
                font.pixelSize: 13
                color: root.tokenError
                visible: root.failCount > 0
                text: visible ? "Incorrect password (" + root.failCount + ")" : ""
            }
        }

        // Minimal thin-icon power row directly below the form
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 28
            topPadding: 8

            component PowerAction: Item {
                property string icon: ""
                property string label: ""
                signal triggered()

                width: 58
                height: 44

                Column {
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 19
                        color: actionMouse.containsMouse
                            ? root.tokenAccent
                            : root.withAlpha(root.tokenText, 0.56)
                        text: icon
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: "Plus Jakarta Sans"
                        font.pixelSize: 12
                        font.weight: Font.Normal
                        color: actionMouse.containsMouse
                            ? root.tokenText
                            : root.withAlpha(root.tokenText, 0.45)
                        text: label
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                }

                MouseArea {
                    id: actionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: triggered()
                }
            }

            PowerAction {
                icon: ""
                label: "Shutdown"
                onTriggered: if (typeof sddm !== "undefined") sddm.powerOff()
            }

            PowerAction {
                icon: ""
                label: "Restart"
                onTriggered: if (typeof sddm !== "undefined") sddm.reboot()
            }

            PowerAction {
                icon: ""
                label: "Sleep"
                onTriggered: if (typeof sddm !== "undefined") sddm.suspend()
            }
        }
    }

    // Subtle bottom session indicator aligned with the left stack
    Text {
        x: mainStack.x
        width: mainStack.width
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        horizontalAlignment: Text.AlignHCenter
        font.family: "Plus Jakarta Sans"
        font.pixelSize: 12
        color: root.withAlpha(root.tokenText, 0.34)
        text: "Environment (" + root.sessionName + ")"
    }

    Timer {
        id: clockTimer
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            const now = new Date();
            hourLabel.text = Qt.formatDateTime(now, "HH");
            minuteLabel.text = Qt.formatDateTime(now, "mm");
            dateLabel.text = Qt.formatDateTime(now, "dddd, MMMM d");
        }
    }

    function attemptLogin() {
        if (root.authenticating)
            return;
        if (root.targetUser.length === 0 || passwordInput.text.length === 0)
            return;
        root.authenticating = true;
        sddm.login(root.targetUser, passwordInput.text, root.sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginSucceeded() {
            root.authenticating = false;
        }
        function onLoginFailed() {
            root.authenticating = false;
            root.failCount += 1;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
        }
    }

    Component.onCompleted: passwordInput.forceActiveFocus()
}
