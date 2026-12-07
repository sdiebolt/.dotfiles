import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

// App tray icons, folded behind a chevron until clicked.
Row {
    id: root
    required property var bar
    // Hovering reveals the icons; clicking the chevron pins them open.
    property bool pinned: false
    readonly property bool expanded: pinned || hover.hovered || linger.running
    spacing: 12

    HoverHandler {
        id: hover
        onHoveredChanged: if (!hovered) linger.restart()
    }

    // Grace period so the icons don't vanish while the pointer crosses a gap.
    Timer {
        id: linger
        interval: 1000
    }

    BarIcon {
        visible: SystemTray.items.values.length > 0
        text: Theme.glyph(root.expanded ? 0xF054 : 0xF053)
        color: root.pinned ? Theme.accent : Theme.muted
        onClicked: root.pinned = !root.pinned
    }

    Repeater {
        model: root.expanded ? SystemTray.items.values : []

        IconImage {
            id: icon
            required property var modelData
            source: modelData.icon
            implicitSize: 14
            anchors.verticalCenter: parent.verticalCenter

            QsMenuAnchor {
                id: menu
                menu: icon.modelData.menu
                anchor.window: root.bar
                anchor.onAnchoring: {
                    const p = icon.mapToItem(root.bar.contentItem, 0, icon.height)
                    menu.anchor.rect = Qt.rect(p.x, root.bar.height, icon.width, 1)
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && !icon.modelData.onlyMenu) icon.modelData.activate()
                    else if (icon.modelData.hasMenu) menu.open()
                }
            }
        }
    }
}
