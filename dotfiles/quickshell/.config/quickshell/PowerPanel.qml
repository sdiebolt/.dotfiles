import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

// Battery details and power profile picker.
Popup {
    id: root
    contentWidth: 280

    readonly property var battery: UPower.displayDevice

    function duration(seconds) {
        if (!seconds) return ""
        const h = Math.floor(seconds / 3600)
        const m = Math.round((seconds % 3600) / 60)
        return h > 0 ? h + " h " + m + " min" : m + " min"
    }

    Header { title: "Power" }

    T {
        visible: root.battery.isLaptopBattery
        text: Math.round(root.battery.percentage * 100) + "%"
            + (UPower.onBattery ? "  ·  " + root.duration(root.battery.timeToEmpty) + " left"
                                : root.battery.timeToFull ? "  ·  full in " + root.duration(root.battery.timeToFull) : "  ·  plugged in")
            + (root.battery.changeRate ? "  ·  " + Math.abs(root.battery.changeRate).toFixed(1) + " W" : "")
        Layout.fillWidth: true
    }

    SectionLabel { text: "Power profile" }

    Repeater {
        model: [
            { profile: PowerProfile.PowerSaver, name: "Power saver", glyph: 0xF06C },
            { profile: PowerProfile.Balanced, name: "Balanced", glyph: 0xF24E },
            { profile: PowerProfile.Performance, name: "Performance", glyph: 0xF0E7 }
        ]

        ListRow {
            required property var modelData
            visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
            glyph: Theme.glyph(modelData.glyph)
            title: modelData.name
            highlighted: PowerProfiles.profile === modelData.profile
            onClicked: PowerProfiles.profile = modelData.profile
        }
    }
}
