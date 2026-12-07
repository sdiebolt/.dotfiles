import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

Row {
    id: root
    required property var bar
    spacing: 12

    Repeater {
        model: SystemTray.items.values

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
