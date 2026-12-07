import QtQuick
import QtQuick.Layouts

// Panel title with an optional on/off switch.
RowLayout {
    id: root
    property string title
    property bool showSwitch: false
    property bool checked: false
    signal toggled

    Layout.fillWidth: true
    Layout.bottomMargin: 4

    T {
        text: root.title
        font.bold: true
        font.pixelSize: Theme.fontSize + 1
        Layout.fillWidth: true
    }

    Rectangle {
        visible: root.showSwitch
        implicitWidth: 34
        implicitHeight: 18
        color: root.checked ? Theme.accent : Theme.surfaceAlt

        Rectangle {
            width: 12
            height: 12
            y: 3
            x: root.checked ? parent.width - width - 3 : 3
            color: root.checked ? Theme.surface : Theme.muted
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggled()
        }
    }
}
