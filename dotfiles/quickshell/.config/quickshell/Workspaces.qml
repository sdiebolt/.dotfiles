import QtQuick
import Quickshell.Hyprland

// Workspaces 1-5 always, plus any other one in use.
Row {
    id: root
    spacing: 3

    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    readonly property var ids: {
        const set = new Set([1, 2, 3, 4, 5])
        for (const w of Hyprland.workspaces.values) if (w.id > 0) set.add(w.id)
        return Array.from(set).sort((a, b) => a - b)
    }

    function used(id) {
        for (const w of Hyprland.workspaces.values) if (w.id === id) return true
        return false
    }

    Repeater {
        model: root.ids

        BarIcon {
            required property int modelData
            text: modelData === root.activeId ? Theme.glyph(0xF14FB) : String(modelData % 10)
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            active: modelData === root.activeId
            opacity: active || root.used(modelData) ? 1 : 0.5
            width: 18
            onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${modelData} })`)
        }
    }
}
