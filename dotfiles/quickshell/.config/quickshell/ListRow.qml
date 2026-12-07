import QtQuick
import QtQuick.Layouts

// One selectable line: glyph, title, optional detail, trailing text.
Rectangle {
    id: root
    property string glyph: ""
    property string title: ""
    property string detail: ""
    property string trailing: ""
    property bool highlighted: false
    property bool busy: false
    signal clicked

    Layout.fillWidth: true
    implicitHeight: 34
    color: area.containsMouse ? Theme.surfaceAlt : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 10

        Icon {
            text: root.glyph
            color: root.highlighted ? Theme.accent : Theme.fg
            Layout.preferredWidth: 18
        }

        T {
            text: root.title
            color: root.highlighted ? Theme.accent : Theme.fg
            Layout.fillWidth: true
        }

        T {
            text: root.busy ? "…" : root.trailing
            color: Theme.muted
            font.pixelSize: Theme.fontSize - 1
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
