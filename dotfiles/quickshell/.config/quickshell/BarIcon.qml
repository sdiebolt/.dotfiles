import QtQuick

// Clickable glyph in the bar.
Icon {
    id: root
    signal clicked
    signal rightClicked
    property bool active: false
    readonly property alias hovered: area.containsMouse

    color: active ? Theme.accent : area.containsMouse ? Theme.accent : Theme.fg
    height: Theme.barHeight
    width: Math.max(16, implicitWidth)

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
