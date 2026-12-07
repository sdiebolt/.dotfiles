import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

// Bluetooth panel: paired devices first, nearby ones while the panel is open.
Popup {
    id: root
    contentWidth: 320

    readonly property var adapter: Bluetooth.defaultAdapter
    // Plain values only, resolved back to devices by address on click.
    readonly property var rows: Bluetooth.devices ? toRows(Bluetooth.devices.values) : []

    function toRows(devices) {
        const out = []
        for (const d of devices) {
            if (!d.paired && !d.name) continue
            out.push({
                address: d.address,
                name: d.name || d.address,
                connected: d.connected,
                paired: d.paired,
                busy: d.pairing || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting,
                battery: d.batteryAvailable ? Math.round(d.battery * 100) : -1
            })
        }
        return out.sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
    }

    function deviceFor(address) {
        for (const d of Bluetooth.devices.values) if (d.address === address) return d
        return null
    }

    function activate(row) {
        const d = deviceFor(row.address)
        if (!d) return
        if (d.connected) return d.disconnect()
        if (d.paired) return d.connect()
        d.trusted = true
        d.pair()
    }

    onOpenChanged: if (adapter && adapter.enabled) adapter.discovering = open

    Header {
        title: "Bluetooth"
        showSwitch: root.adapter !== null
        checked: root.adapter !== null && root.adapter.enabled
        onToggled: root.adapter.enabled = !root.adapter.enabled
    }

    T {
        visible: root.adapter === null
        text: "No Bluetooth adapter"
        color: Theme.muted
    }

    SectionLabel {
        visible: pairedRepeater.count > 0
        text: "Devices"
    }

    Repeater {
        id: pairedRepeater
        model: root.adapter && root.adapter.enabled ? root.rows.filter(r => r.paired) : []

        ListRow {
            required property var modelData
            glyph: Theme.glyph(modelData.connected ? 0xF00B1 : 0xF00AF)
            title: modelData.name
            highlighted: modelData.connected
            busy: modelData.busy
            trailing: (modelData.battery >= 0 ? modelData.battery + "%  " : "") + (modelData.connected ? "Connected" : "")
            onClicked: root.activate(modelData)
        }
    }

    SectionLabel {
        visible: root.adapter !== null && root.adapter.enabled
        text: root.adapter && root.adapter.discovering ? "Nearby (scanning…)" : "Nearby"
    }

    Repeater {
        model: root.adapter && root.adapter.enabled ? root.rows.filter(r => !r.paired) : []

        ListRow {
            required property var modelData
            glyph: Theme.glyph(0xF00AF)
            title: modelData.name
            busy: modelData.busy
            trailing: "Pair"
            onClicked: root.activate(modelData)
        }
    }
}
