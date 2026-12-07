import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Current layout from kb_layout ("us,fr" -> US/FR); click to switch.
BarIcon {
    id: root
    property var layouts: []
    property int index: 0

    visible: layouts.length > 1
    text: layouts.length ? layouts[index].toUpperCase() : ""
    font.family: Theme.font
    font.pixelSize: Theme.fontSize - 1
    // switchxkblayout is a hyprctl command, not a dispatcher. An absolute index
    // on "all" keeps every keyboard device in step, unlike "next".
    onClicked: Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", String((index + 1) % layouts.length)])

    Process {
        id: query
        running: true
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                const kb = JSON.parse(text).keyboards.find(k => k.main)
                if (!kb) return
                root.layouts = kb.layout.split(",")
                root.index = kb.active_layout_index
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout" || event.name === "configreloaded") query.running = true
        }
    }
}
