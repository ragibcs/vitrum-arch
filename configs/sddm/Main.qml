import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#07132e"
    readonly property bool compact: height < 720
    property bool busy: false
    property date now: new Date()
    property string failure: ""
    property string powerAction: ""
    property bool editingName: !userModel.lastUser
    function submit() {
        if (busy || session.currentIndex < 0) return
        if (!username.text.trim()) {
            editingName = true
            username.forceActiveFocus()
            return
        }
        busy = true
        failure = ""
        sddm.login(username.text.trim(), password.text, session.currentIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.clear()
            password.forceActiveFocus()
            root.failure = "Sign-in failed. Please try again."
        }
    }
    Timer {
        interval: Math.max(100, 60000 - (root.now.getTime() % 60000))
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }
    Image {
        anchors.fill: parent
        source: "twilight.png"
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#35051332" }
            GradientStop { position: 0.43; color: "#00051332" }
            GradientStop { position: 0.74; color: "#4403122d" }
            GradientStop { position: 1; color: "#ba040d22" }
        }
    }
    component Caption: Text {
        font.family: "Inter"
        font.pixelSize: 15
        textFormat: Text.PlainText
        color: "#f9f7ff"
    }
    component Action: Button {
        id: action
        padding: 11
        horizontalPadding: 17
        hoverEnabled: true
        contentItem: Caption {
            text: action.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: 14
        }
        background: Rectangle {
            radius: height / 2
            color: action.down ? "#805878b1" : action.hovered ? "#605878b1" : "#99132247"
            border.color: action.visualFocus ? "#ffd5ba" : "#44cedbff"
        }
    }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.09
        spacing: 0
        Caption {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd, MMMM d")
            font.pixelSize: root.compact ? 18 : 24
            font.weight: Font.Medium
        }
        Caption {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "hh:mm")
            font.pixelSize: Math.min(148, root.height * 0.145)
            font.weight: Font.DemiBold
            font.letterSpacing: -4
        }
    }
    Column {
        width: Math.min(340, parent.width - 36)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.max(64, root.height * 0.076)
        spacing: 10
        enabled: !root.busy
        Rectangle {
            visible: !root.compact
            anchors.horizontalCenter: parent.horizontalCenter
            width: 62
            height: width
            radius: width / 2
            border.color: "#cceae6ff"
            gradient: Gradient {
                GradientStop { position: 0; color: "#ffe1c9" }
                GradientStop { position: 0.56; color: "#d1beff" }
                GradientStop { position: 1; color: "#92baff" }
            }
            Caption {
                anchors.centerIn: parent
                text: username.text.trim().charAt(0).toUpperCase() || "V"
                color: "#1c2850"
                font.pixelSize: 29
                font.weight: Font.DemiBold
            }
        }
        Action {
            visible: !root.editingName
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, parent.width)
            text: username.text + "  ▾"
            Accessible.name: "Change user"
            onClicked: {
                root.editingName = true
                password.clear()
                username.forceActiveFocus()
                username.selectAll()
            }
        }
        component Field: TextField {
            id: field
            width: parent.width
            height: 50
            leftPadding: 21
            color: "white"
            font.family: "Inter"
            font.pixelSize: 16
            placeholderTextColor: "#d3dcf5"
            selectionColor: "#715ea6"
            background: Rectangle {
                radius: 25
                color: "#dd101d3e"
                border.color: field.activeFocus ? "#ffcdb7" : "#80c3d1ff"
            }
        }
        Field {
            id: username
            visible: root.editingName
            placeholderText: "Username"
            text: userModel.lastUser || ""
            onAccepted: password.forceActiveFocus()
        }
        Field {
            id: password
            placeholderText: "Password"
            echoMode: TextInput.Password
            rightPadding: 56
            onAccepted: root.submit()
            onTextEdited: root.failure = ""
            Button {
                id: enter
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                Accessible.name: "Sign in"
                hoverEnabled: true
                contentItem: Caption {
                    text: "→"
                    font.pixelSize: 23
                    color: "#101d3e"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 19
                    color: enter.hovered || enter.visualFocus ? "#fff1dc" : "#ffceb9"
                }
                onClicked: root.submit()
            }
        }
        Caption {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.busy ? "Signing in…" : root.failure
            color: root.busy ? "#ffffff" : "#ffc9c3"
            height: 24
        }
    }
    RowLayout {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.compact ? 12 : 24 }
        spacing: 8
        ComboBox {
            id: session
            model: sessionModel
            textRole: "name"
            currentIndex: Math.max(0, sessionModel.lastIndex)
            Layout.preferredWidth: Math.min(root.width * 0.34, 240)
            implicitHeight: 40
            leftPadding: 16
            rightPadding: 32
            Accessible.name: "Desktop session"
            contentItem: Caption { text: session.displayText; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter; font.pixelSize: 14 }
            indicator: Caption { x: session.width - 24; anchors.verticalCenter: parent.verticalCenter; text: "▾" }
            background: Rectangle { radius: 20; color: "#aa101d3e"; border.color: session.visualFocus ? "#ffd5ba" : "#44cedbff" }
            palette.base: "#132046"
            palette.text: "white"
            palette.buttonText: "white"
            palette.highlight: "#485986"
            palette.window: "#132046"
        }
        Item { Layout.fillWidth: true }
        Action {
            text: root.powerAction ? "Cancel" : "Restart"
            visible: !!root.powerAction || sddm.canReboot
            onClicked: root.powerAction = root.powerAction ? "" : "Restart"
        }
        Action {
            text: root.powerAction ? "Confirm " + root.powerAction.toLowerCase() : "Shut down"
            visible: !!root.powerAction || sddm.canPowerOff
            onClicked: {
                if (!root.powerAction) root.powerAction = "Shut down"
                else if (root.powerAction === "Restart") sddm.reboot()
                else sddm.powerOff()
            }
        }
    }
    Caption {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        text: "Powered by ragibcs"
        font.pixelSize: 12
        color: "#c9d5ed"
    }
    Timer {
        interval: 5000
        running: root.powerAction !== ""
        onTriggered: root.powerAction = ""
    }
    Component.onCompleted: (editingName ? username : password).forceActiveFocus()
}
