import QtQuick
import QtTest
import "../../archiso/airootfs/usr/share/sddm/themes/umbrella-sddm" as Theme

Item {
    width: 1024
    height: 768

    QtObject {
        id: sddm
        property int requestedSession: -1
        signal loginFailed()
        function login(user, password, session) {
            requestedSession = session
        }
    }
    QtObject { id: userModel; property string lastUser: "test-user" }
    QtObject { id: config; property string background: ""; property string logo: "" }
    QtObject { id: keyboard; property bool capsLock: false }
    ListModel {
        id: sessionModel
        property int lastIndex: 1
        ListElement { name: "Plasma" }
        ListElement { name: "Plasma (X11)" }
    }

    Theme.Main { id: greeter; anchors.fill: parent }

    TestCase {
        name: "UmbrellaGreeter"
        when: windowShown

        function test_authentication() {
            const selector = findChild(greeter, "sessionSelector")
            verify(selector, "A session selector is required")
            compare(selector.currentIndex, 1)

            const password = findChild(greeter, "password")
            const button = findChild(greeter, "loginButton")
            const status = findChild(greeter, "loginStatus")
            password.text = "incorrect"
            mouseClick(button)
            compare(sddm.requestedSession, 1)
            sddm.loginFailed()
            compare(password.text, "")
            verify(status.visible)
            verify(password.activeFocus)

            selector.currentIndex = 0
            password.text = "retry"
            keyClick(Qt.Key_Return)
            compare(sddm.requestedSession, 0)
            verify(!status.visible)
        }
    }
}
