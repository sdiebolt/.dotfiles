import QtQuick

// Small selectable option, e.g. a scale or refresh rate.
Rectangle {
    id: root
    property string label
    property bool selected: false
    signal clicked

    implicitWidth: text.implicitWidth + 16
    implicitHeight: 26
    color: selected ? Theme.accent : area.containsMouse ? Theme.surfaceAlt : "transparent"
    border.color: selected ? Theme.accent : Theme.surfaceAlt
    border.width: 1

    T {
        id: text
        anchors.centerIn: parent
        text: root.label
        color: root.selected ? Theme.surface : Theme.fg
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
