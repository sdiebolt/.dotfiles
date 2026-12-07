import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

// Audio panel: output volume, output picker, per-app mixer, mic.
Popup {
    id: root
    contentWidth: 360

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []
    readonly property var outputs: nodes.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var streams: nodes.filter(n => n.isSink && n.isStream && n.audio)

    function label(n) {
        if (!n) return ""
        const p = n.properties || {}
        return n.isStream ? (p["application.name"] || p["media.name"] || n.name) : (n.description || n.nickname || n.name)
    }

    // Volume and mute only update for tracked nodes.
    PwObjectTracker { objects: [root.sink, root.source].concat(root.streams) }

    Header { title: "Sound" }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        BarIcon {
            text: Theme.glyph(root.sink && root.sink.audio.muted ? 0xF075F : 0xF057E)
            onClicked: root.sink.audio.muted = !root.sink.audio.muted
        }
        Slider {
            value: root.sink ? root.sink.audio.volume : 0
            dimmed: root.sink !== null && root.sink.audio.muted
            onMoved: v => root.sink.audio.volume = v
        }
        T {
            text: root.sink ? Math.round(root.sink.audio.volume * 100) + "%" : ""
            color: Theme.muted
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
        }
    }

    RowLayout {
        visible: root.source !== null
        Layout.fillWidth: true
        spacing: 10

        BarIcon {
            text: Theme.glyph(root.source && root.source.audio.muted ? 0xF036D : 0xF036C)
            onClicked: root.source.audio.muted = !root.source.audio.muted
        }
        Slider {
            value: root.source ? root.source.audio.volume : 0
            dimmed: root.source !== null && root.source.audio.muted
            onMoved: v => root.source.audio.volume = v
        }
        T {
            text: root.source ? Math.round(root.source.audio.volume * 100) + "%" : ""
            color: Theme.muted
            Layout.preferredWidth: 36
            horizontalAlignment: Text.AlignRight
        }
    }

    SectionLabel { text: "Output" }

    Repeater {
        model: root.outputs

        ListRow {
            required property var modelData
            glyph: Theme.glyph(0xF04C3)
            title: root.label(modelData)
            highlighted: root.sink !== null && modelData.id === root.sink.id
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }

    SectionLabel {
        visible: root.streams.length > 0
        text: "Apps"
    }

    Repeater {
        model: root.streams

        ColumnLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 2

            T {
                text: root.label(modelData)
                Layout.fillWidth: true
            }
            Slider {
                value: modelData.audio.volume
                dimmed: modelData.audio.muted
                onMoved: v => modelData.audio.volume = v
            }
        }
    }

    ListRow {
        glyph: Theme.glyph(0xF0493)
        title: "Mixer (wiremix)"
        onClicked: {
            root.bar.openPanel = null
            Quickshell.execDetached(["ghostty", "--class=TUI.float", "-e", "wiremix"])
        }
    }
}
