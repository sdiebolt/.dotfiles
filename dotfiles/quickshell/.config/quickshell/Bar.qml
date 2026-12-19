import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData

    // One panel open at a time, across the whole bar.
    property var openPanel: null
    function toggle(panel) { openPanel = openPanel === panel ? null : panel }

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bar

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
    }

    BarIcon {
        id: clock
        anchors.centerIn: parent
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        // Pinned to English: the system LC_TIME is French.
        text: Qt.locale("en_GB").toString(systemClock.date, "dddd HH:mm")
        active: bar.openPanel === calendarPanel
        onClicked: bar.toggle(calendarPanel)

        SystemClock {
            id: systemClock
            precision: SystemClock.Minutes
        }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16

        Tray { bar: bar }

        KeyboardLayout {}

        Dnd {}

        Tailscale {
            id: tsIcon
            active: bar.openPanel === tsPanel
            onClicked: bar.toggle(tsPanel)
        }

        BarIcon {
            id: btIcon
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)
            visible: adapter !== null
            text: Theme.glyph(!adapter || !adapter.enabled ? 0xF00B2 : connected ? 0xF00B1 : 0xF00AF)
            active: bar.openPanel === btPanel
            onClicked: bar.toggle(btPanel)
        }

        BarIcon {
            id: netIcon
            readonly property var devices: Networking.devices ? Networking.devices.values : []
            readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected)
            readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected)
            readonly property var current: wifi && wifi.networks ? wifi.networks.values.find(n => n.connected) : null
            text: Networking.connectivity === NetworkConnectivity.Portal ? Theme.glyph(0xF092B)
                : wired ? Theme.glyph(0xF0002)
                : current ? Theme.wifiGlyph(current.signalStrength)
                : Theme.glyph(0xF092E)
            active: bar.openPanel === netPanel
            onClicked: bar.toggle(netPanel)
        }

        BarIcon {
            id: audioIcon
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
            PwObjectTracker { objects: [audioIcon.sink] }
            text: !sink || !sink.audio || sink.audio.muted ? Theme.glyph(0xF075F)
                : Theme.glyph(volume < 0.34 ? 0xF026 : volume < 0.67 ? 0xF027 : 0xF028)
            active: bar.openPanel === audioPanel
            onClicked: bar.toggle(audioPanel)
            onRightClicked: if (sink && sink.audio) sink.audio.muted = !sink.audio.muted
        }

        BarIcon {
            id: displayIcon
            text: Theme.glyph(0xF0379)
            active: bar.openPanel === displayPanel
            onClicked: bar.toggle(displayPanel)
        }

        BarIcon {
            id: powerIcon
            readonly property var battery: UPower.displayDevice
            visible: battery.isLaptopBattery
            text: battery.state === UPowerDeviceState.FullyCharged ? Theme.glyph(0xF06A5)
                : Theme.batteryGlyph(battery.percentage, !UPower.onBattery)
            color: active ? Theme.accent
                : UPower.onBattery && battery.percentage <= 0.1 ? Theme.red
                : UPower.onBattery && battery.percentage <= 0.2 ? Theme.yellow
                : Theme.fg
            active: bar.openPanel === powerPanel
            onClicked: bar.toggle(powerPanel)
        }
    }

    CalendarPanel { id: calendarPanel; bar: bar; anchorItem: clock }
    BluetoothPanel { id: btPanel; bar: bar; anchorItem: btIcon }
    NetworkPanel { id: netPanel; bar: bar; anchorItem: netIcon }
    TailscalePanel { id: tsPanel; bar: bar; anchorItem: tsIcon; service: tsIcon }
    AudioPanel { id: audioPanel; bar: bar; anchorItem: audioIcon }
    DisplayPanel { id: displayPanel; bar: bar; anchorItem: displayIcon }
    PowerPanel { id: powerPanel; bar: bar; anchorItem: powerIcon }
}
