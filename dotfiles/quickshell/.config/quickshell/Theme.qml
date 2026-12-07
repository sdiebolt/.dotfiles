pragma Singleton
import QtQuick
import Quickshell

// Catppuccin Mocha, flat and square like Omarchy.
Singleton {
    readonly property color bar: "#181824"
    readonly property color surface: "#1e1e2e"
    readonly property color surfaceAlt: "#313244"
    readonly property color fg: "#cdd6f4"
    readonly property color muted: "#6c7086"
    readonly property color accent: "#89b4fa"
    readonly property color red: "#f38ba8"
    readonly property color yellow: "#f9e2af"
    readonly property color green: "#a6e3a1"

    readonly property string font: "Monaspace Neon NF"
    readonly property string iconFont: "Symbols Nerd Font Mono"
    readonly property int fontSize: 14
    readonly property int barHeight: 30
    readonly property int border: 2
    readonly property int gap: 6

    function glyph(cp) { return String.fromCodePoint(cp) }

    function wifiGlyph(strength) {
        const icons = [0xF092F, 0xF091F, 0xF0922, 0xF0925, 0xF0928]
        return glyph(icons[Math.max(0, Math.min(4, Math.floor(strength * 5)))])
    }

    function batteryGlyph(fraction, charging) {
        const charge = [0xF089C, 0xF0086, 0xF0087, 0xF0088, 0xF089D, 0xF0089, 0xF089E, 0xF008A, 0xF008B, 0xF0085]
        const drain = [0xF007A, 0xF007B, 0xF007C, 0xF007D, 0xF007E, 0xF007F, 0xF0080, 0xF0081, 0xF0082, 0xF0079]
        const i = Math.max(0, Math.min(9, Math.floor(fraction * 10)))
        return glyph((charging ? charge : drain)[i])
    }
}
