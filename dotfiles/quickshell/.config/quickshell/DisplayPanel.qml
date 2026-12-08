import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Brightness, scale, resolution, refresh rate and layout, as in Omarchy's
// display panel. Changes apply through `hyprctl eval` and are saved per
// physical monitor (by description) to a Lua file hyprland.lua loads.
Popup {
    id: root
    contentWidth: 380

    readonly property string backlight: "nvidia_0"
    readonly property var scales: [1, 1.25, 1.6, 2]
    readonly property string statePath: Quickshell.env("HOME") + "/.local/state/hypr/monitors.lua"

    property var monitors: []
    property string selectedName: ""
    property int brightness: 0
    readonly property var current: monitors.find(m => m.name === selectedName) || monitors[0] || null

    // Logical size, as Hyprland lays monitors out.
    function logical(m) {
        const w = Math.round(m.width / m.scale), h = Math.round(m.height / m.scale)
        return m.transform % 2 ? { w: h, h: w } : { w: w, h: h }
    }

    function modes(m) {
        return m.availableModes.map(s => {
            const r = s.match(/^(\d+)x(\d+)@([\d.]+)Hz$/)
            return { w: +r[1], h: +r[2], hz: +r[3] }
        })
    }

    function resolutions(m) {
        const seen = new Set(), out = []
        for (const mode of modes(m)) {
            const key = mode.w + "x" + mode.h
            if (!seen.has(key)) { seen.add(key); out.push(mode) }
        }
        return out.sort((a, b) => b.w * b.h - a.w * a.h)
    }

    function rates(m) {
        return modes(m).filter(x => x.w === m.width && x.h === m.height).map(x => x.hz).sort((a, b) => b - a)
    }

    function rule(m, change) {
        const s = Object.assign({
            mode: m.width + "x" + m.height + "@" + m.refreshRate.toFixed(2),
            position: m.x + "x" + m.y,
            scale: m.scale
        }, change)
        // JSON string quoting is valid Lua for plain descriptions.
        return "hl.monitor({ output = " + JSON.stringify("desc:" + m.description)
            + ", mode = \"" + s.mode + "\", position = \"" + s.position + "\", scale = " + s.scale + " })"
    }

    // changes: { monitorName: { mode?, position?, scale? } }
    function apply(changes) {
        const lines = monitors.map(m => rule(m, changes[m.name] || {}))
        Quickshell.execDetached(["hyprctl", "eval", lines.join("\n")])
        save(lines)
        refreshLater.restart()
    }

    function save(lines) {
        // Keep saved rules for monitors that aren't plugged in right now.
        const connected = new Set(monitors.map(m => "desc:" + m.description))
        const kept = (stateFile.text() || "").split("\n").filter(l => {
            const r = l.match(/output = "([^"]*)"/)
            return r && !connected.has(r[1])
        })
        stateFile.setText("-- Written by the Quickshell display panel.\n" + kept.concat(lines).join("\n") + "\n")
    }

    function setBrightness(v) {
        brightness = Math.max(1, Math.round(v * 100))
        Quickshell.execDetached(["brightnessctl", "-d", backlight, "set", brightness + "%"])
    }

    onOpenChanged: if (open) refresh()
    function refresh() { monitorQuery.running = true; brightnessQuery.running = true }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.local/state/hypr"])

    FileView {
        id: stateFile
        path: root.statePath
        blockLoading: true
        printErrors: false
    }

    Timer { id: refreshLater; interval: 600; onTriggered: root.refresh() }

    Process {
        id: monitorQuery
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { onStreamFinished: root.monitors = JSON.parse(text) }
    }

    Process {
        id: brightnessQuery
        command: ["brightnessctl", "-d", root.backlight, "-m"]
        stdout: StdioCollector { onStreamFinished: root.brightness = parseInt(text.split(",")[3]) || 0 }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (root.open && event.name.startsWith("monitor")) refreshLater.restart()
        }
    }

    Header { title: "Display" }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        Icon { text: Theme.glyph(0xF00DF) }
        Slider {
            value: root.brightness / 100
            onMoved: v => root.setBrightness(v)
        }
        T {
            text: root.brightness + "%"
            color: Theme.muted
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
        }
    }

    // Layout map, only useful with several monitors: drag one, it snaps
    // against the nearest edge of another.
    SectionLabel { visible: root.monitors.length > 1; text: "Layout" }

    Item {
        id: map
        visible: root.monitors.length > 1
        Layout.fillWidth: true
        Layout.preferredHeight: 150

        readonly property var bounds: {
            let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity
            for (const m of root.monitors) {
                const s = root.logical(m)
                x0 = Math.min(x0, m.x); y0 = Math.min(y0, m.y)
                x1 = Math.max(x1, m.x + s.w); y1 = Math.max(y1, m.y + s.h)
            }
            return { x: x0, y: y0, w: x1 - x0, h: y1 - y0 }
        }
        // Leave room to drag a monitor to any side.
        readonly property real k: Math.min(width / (bounds.w * 2), height / (bounds.h * 2))
        readonly property real ox: (width - bounds.w * k) / 2 - bounds.x * k
        readonly property real oy: (height - bounds.h * k) / 2 - bounds.y * k

        function snap(name, px, py) {
            const m = root.monitors.find(x => x.name === name)
            const s = root.logical(m)
            let best = null
            for (const o of root.monitors) {
                if (o.name === name) continue
                const os = root.logical(o)
                const alongY = Math.max(o.y - s.h, Math.min(py, o.y + os.h))
                const alongX = Math.max(o.x - s.w, Math.min(px, o.x + os.w))
                for (const c of [
                    { x: o.x + os.w, y: alongY }, { x: o.x - s.w, y: alongY },
                    { x: alongX, y: o.y + os.h }, { x: alongX, y: o.y - s.h }
                ]) {
                    const d = Math.hypot(c.x - px, c.y - py)
                    if (!best || d < best.d) best = { x: Math.round(c.x), y: Math.round(c.y), d: d }
                }
            }
            if (!best) return
            const change = {}
            change[name] = { position: best.x + "x" + best.y }
            root.apply(change)
        }

        Repeater {
            model: root.monitors

            Rectangle {
                id: tile
                required property var modelData
                readonly property var size: root.logical(modelData)
                x: map.ox + modelData.x * map.k
                y: map.oy + modelData.y * map.k
                width: size.w * map.k
                height: size.h * map.k
                color: modelData.name === root.current.name ? Theme.surfaceAlt : Theme.surface
                border.color: modelData.name === root.current.name ? Theme.accent : Theme.muted
                border.width: 1

                T {
                    anchors.centerIn: parent
                    text: tile.modelData.name
                    font.pixelSize: Theme.fontSize - 2
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.SizeAllCursor
                    drag.target: tile
                    onPressed: root.selectedName = tile.modelData.name
                    onReleased: {
                        const px = (tile.x - map.ox) / map.k, py = (tile.y - map.oy) / map.k
                        // Snap back visually; the refresh moves it to where Hyprland puts it.
                        tile.x = Qt.binding(() => map.ox + tile.modelData.x * map.k)
                        tile.y = Qt.binding(() => map.oy + tile.modelData.y * map.k)
                        if (Math.hypot(px - tile.modelData.x, py - tile.modelData.y) > 20) map.snap(tile.modelData.name, px, py)
                    }
                }
            }
        }
    }

    // Which monitor the settings below apply to.
    Flow {
        visible: root.monitors.length > 1
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: root.monitors
            Chip {
                required property var modelData
                label: modelData.name
                selected: root.current !== null && modelData.name === root.current.name
                onClicked: root.selectedName = modelData.name
            }
        }
    }

    T {
        visible: root.current !== null
        text: root.current ? root.current.description : ""
        color: Theme.muted
        font.pixelSize: Theme.fontSize - 2
        Layout.fillWidth: true
    }

    SectionLabel { text: "Scale" }
    Flow {
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: root.scales
            Chip {
                required property real modelData
                label: modelData + "×"
                selected: root.current !== null && Math.abs(root.current.scale - modelData) < 0.01
                onClicked: {
                    const change = {}
                    change[root.current.name] = { scale: modelData }
                    root.apply(change)
                }
            }
        }
    }

    SectionLabel { text: "Resolution" }
    Flow {
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: root.current ? root.resolutions(root.current) : []
            Chip {
                required property var modelData
                label: modelData.w + "×" + modelData.h
                selected: modelData.w === root.current.width && modelData.h === root.current.height
                onClicked: {
                    // Highest refresh rate the new resolution offers.
                    const hz = Math.max(...root.modes(root.current).filter(x => x.w === modelData.w && x.h === modelData.h).map(x => x.hz))
                    const change = {}
                    change[root.current.name] = { mode: modelData.w + "x" + modelData.h + "@" + hz.toFixed(2) }
                    root.apply(change)
                }
            }
        }
    }

    SectionLabel { text: "Refresh rate" }
    Flow {
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: root.current ? root.rates(root.current) : []
            Chip {
                required property real modelData
                label: Math.round(modelData) + " Hz"
                selected: Math.abs(modelData - root.current.refreshRate) < 0.5
                onClicked: {
                    const change = {}
                    change[root.current.name] = { mode: root.current.width + "x" + root.current.height + "@" + modelData.toFixed(2) }
                    root.apply(change)
                }
            }
        }
    }
}
