import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root
    anchors.fill: parent
    color: "#f8efd9"

    property real uiScale: Math.min(width / 1920, height / 1080)

    // login state
    property bool busy: false    // waiting for sddm after submitting
    property bool failed: false  // last attempt was rejected

    function login() {
        if (busy)
            return
        busy = true
        failed = false
        sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
    }

    // soft sage/cream gradient wash over the wallpaper
    Image {
        id: bg
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#3d3626"; }
            GradientStop { position: 1.0; color: "#2a2e22"; }
        }
        opacity: 0.35
    }

    // clock, top center
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 60
        spacing: 4
        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#fdf7e9"
            font.family: "Lora, Georgia, serif"
            font.italic: true
            font.pixelSize: 46 * root.uiScale
            text: Qt.formatTime(new Date(), "hh:mm")
        }
        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#efe4c8"
            font.family: "Lora, Georgia, serif"
            font.pixelSize: 20 * root.uiScale
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
        }
    }
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {
            var now = new Date()
            clockText.text = Qt.formatTime(now, "hh:mm")
            dateText.text = Qt.formatDate(now, "dddd, MMMM d")
        }
    }

    // login card; laid out at 1080p size and scaled with the screen like the clock
    Rectangle {
        id: card
        width: 380
        height: form.implicitHeight + 50
        radius: 24
        // only the card fill is see-through (#AARRGGBB, 99 = 60%); text, field
        // and border stay solid. Using `opacity` here would fade everything.
        color: "#99f8efd9"
        border.color: "#86a05c"
        border.width: 2
        anchors.centerIn: parent
        scale: root.uiScale

        Column {
            id: form
            anchors.centerIn: parent
            spacing: 14
            width: parent.width - 60

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "🪷 welcome back 🪷"
                font.family: "Lora, Georgia, serif"
                font.pixelSize: 22
                color: "#3b3326"
            }

            // single user: plain name; several users: a picker
            Text {
                visible: userModel.count <= 1
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: userCombo.currentText
                font.family: "Lora, Georgia, serif"
                font.pixelSize: 16
                color: "#4a5035"
            }
            ComboBox {
                id: userCombo
                visible: userModel.count > 1
                width: parent.width
                height: 22
                font.pixelSize: 15
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex

                contentItem: Text {
                    text: userCombo.displayText
                    font: userCombo.font
                    color: "#3b3326"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    radius: 12
                    color: "#f1e6cc"
                    border.color: "#d8c39c"
                }
            }

            Column {
                width: parent.width
                spacing: 4

                TextField {
                    id: passwordField
                    width: parent.width
                    height: 22
                    font.pixelSize: 15
                    echoMode: TextInput.Password
                    placeholderText: "password"
                    focus: true
                    enabled: !root.busy
                    font.family: "Lora, Georgia, serif"
                    horizontalAlignment: TextInput.AlignHCenter
                    verticalAlignment: TextInput.AlignVCenter

                    background: Rectangle {
                        radius: 12
                        color: "#f1e6cc"
                        border.color: root.failed ? "#9b3a22" : "#d8c39c"
                    }
                    onTextEdited: root.failed = false
                    onAccepted: root.login()
                }

                // status line; fixed height so the card doesn't jump
                Text {
                    width: parent.width
                    height: 16
                    horizontalAlignment: Text.AlignHCenter
                    font.family: "Lora, Georgia, serif"
                    font.italic: true
                    font.pixelSize: 13
                    color: root.failed ? "#9b3a22" : "#456b1f"
                    text: root.busy ? "opening…"
                        : root.failed ? "wrong password, try again"
                        : keyboard.capsLock ? "caps lock is on"
                        : ""
                }
            }

            // only shown if there's more than one session to pick from
            ComboBox {
                id: sessionCombo
                visible: sessionCombo.count > 1
                width: parent.width
                height: 22
                font.pixelSize: 15
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex
                enabled: !root.busy

                contentItem: Text {
                    text: sessionCombo.displayText
                    font: sessionCombo.font
                    color: "#3b3326"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    radius: 12
                    color: "#f1e6cc"
                    border.color: "#d8c39c"
                }
            }
        }
    }

    // power links, bottom right, minimal
    component PowerLink: Text {
        id: link
        signal activated()
        color: area.containsMouse ? "#fdf7e9" : "#e9c880"
        font.family: "Lora, Georgia, serif"
        font.pixelSize: 16 * root.uiScale
        font.underline: area.containsMouse
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: link.activated()
        }
    }
    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 30
        spacing: 20
        PowerLink { text: "shutdown"; onActivated: sddm.powerOff() }
        PowerLink { text: "restart"; onActivated: sddm.reboot() }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.failed = true
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
    }

    // start with the cursor in the password field, no click needed
    Component.onCompleted: passwordField.forceActiveFocus()
}
