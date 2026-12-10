import QtQuick
import Quickshell
import Quickshell.Io

// Do not disturb through dunst: click to pause notifications (dunst queues them
// until resumed), right-click to bring back the last dismissed one.
BarIcon {
    id: root
    property bool paused: false

    text: Theme.glyph(paused ? 0xF009B : 0xF009A)
    color: paused ? Theme.red : hovered ? Theme.accent : Theme.fg
    onClicked: toggle.running = true
    onRightClicked: Quickshell.execDetached(["dunstctl", "history-pop"])

    Process {
        id: toggle
        command: ["dunstctl", "set-paused", "toggle"]
        onExited: query.running = true
    }

    Process {
        id: query
        command: ["dunstctl", "is-paused"]
        stdout: StdioCollector {
            onStreamFinished: root.paused = text.trim() === "true"
        }
    }

    // Dunst has no change signal, so poll to catch toggles from elsewhere.
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: query.running = true
    }
}
