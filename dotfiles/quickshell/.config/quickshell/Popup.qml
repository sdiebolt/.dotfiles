import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

// A square card that drops down from a bar icon; clicking elsewhere closes it.
PopupWindow {
    id: root
    required property var bar
    required property Item anchorItem
    property int contentWidth: 340
    default property alias content: column.data
    readonly property bool open: bar.openPanel === root
    readonly property int padding: 14

    visible: open
    color: "transparent"
    implicitWidth: contentWidth
    implicitHeight: Math.min(column.implicitHeight + 2 * padding, 600)

    anchor {
        window: root.bar
        edges: Edges.Top | Edges.Left
        gravity: Edges.Bottom | Edges.Right
        rect.width: 1
        rect.height: 1
        onAnchoring: {
            const p = root.anchorItem.mapToItem(root.bar.contentItem, root.anchorItem.width / 2, 0)
            const maxX = root.bar.width - root.implicitWidth - Theme.gap
            root.anchor.rect.x = Math.round(Math.max(Theme.gap, Math.min(p.x - root.implicitWidth / 2, maxX)))
            root.anchor.rect.y = root.bar.height + Theme.gap
        }
    }

    HyprlandFocusGrab {
        id: grab
        active: root.open
        // Hyprland gives the keyboard to an arbitrary listed window, so the bar joins
        // only after the popup has it; otherwise text fields in the popup get no keys.
        windows: [root]
        onActiveChanged: {
            if (active) Qt.callLater(() => { if (grab.active) grab.windows = [root, root.bar] })
            else windows = [root]
        }
        onCleared: if (root.open) root.bar.openPanel = null
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.surface
        border.color: Theme.accent
        border.width: Theme.border

        Flickable {
            anchors.fill: parent
            anchors.margins: root.padding
            contentHeight: column.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: column
                width: parent.width
                spacing: 6
            }
        }
    }
}
