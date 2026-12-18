import QtQuick
import Quickshell
import Quickshell.Io

// Tailscale status; right-click runs `tailscale up`/`down` (needs `tailscale set --operator=$USER`).
BarIcon {
    id: root
    property bool up: false
    property var status: null

    function toggleUp() { toggle.running = true }
    onRightClicked: toggleUp()

    // Tailscale's mark as a 3×3 dot grid, struck through when down. Drawn like
    // Omarchy's bar does, since Nerd Fonts has no Tailscale glyph:
    // https://github.com/omacom/omarchy/blob/quattro/shell/plugins/panels/tailscale/TailscaleIcon.qml
    Item {
        id: mark
        readonly property real size: Theme.fontSize
        readonly property real dot: Math.max(2, size * 0.24)
        readonly property real mid: (size - dot) / 2
        readonly property real end: size - dot
        anchors.centerIn: parent
        width: size
        height: size

        Repeater {
            // Middle row and bottom centre are lit, the rest faded.
            model: [[0, 0, 0.24], [1, 0, 0.24], [2, 0, 0.24],
                    [0, 1, 1], [1, 1, 1], [2, 1, 1],
                    [0, 2, 0.24], [1, 2, 1], [2, 2, 0.24]]
            Rectangle {
                required property var modelData
                x: [0, mark.mid, mark.end][modelData[0]]
                y: [0, mark.mid, mark.end][modelData[1]]
                width: mark.dot
                height: mark.dot
                radius: width / 2
                color: root.color
                opacity: modelData[2]
            }
        }

        Rectangle {
            visible: !root.up
            anchors.centerIn: parent
            width: parent.width * 1.22
            height: Math.max(2, parent.height * 0.14)
            radius: height / 2
            color: root.color
            rotation: -45
        }
    }

    Process {
        id: toggle
        command: ["tailscale", root.up ? "down" : "up"]
        onExited: query.running = true
    }

    Process {
        id: query
        command: ["tailscale", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.status = JSON.parse(text)
                } catch (e) {
                    root.status = null
                }
                root.up = root.status !== null && root.status.BackendState === "Running"
            }
        }
    }

    // The CLI has no change signal, so poll to catch toggles from elsewhere.
    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: query.running = true
    }
}
