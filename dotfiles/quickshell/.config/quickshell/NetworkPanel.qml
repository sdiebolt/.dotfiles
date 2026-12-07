import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking

// Wi-Fi panel: Quickshell lists networks, nmcli connects (as Omarchy does).
Popup {
    id: root
    contentWidth: 340

    readonly property var wifi: deviceOfType(DeviceType.Wifi)
    readonly property var wired: deviceOfType(DeviceType.Wired)
    // Plain values only: live WifiNetwork objects in delegates can crash
    // Quickshell when NetworkManager drops them mid-scan (see Omarchy's
    // shell/plugins/panels/network/Model.js wifiRow).
    readonly property var rows: wifi && wifi.networks ? toRows(wifi.networks.values) : []
    property string passwordFor: ""
    property string pendingSsid: ""
    property string error: ""

    function deviceOfType(type) {
        const devices = Networking.devices ? Networking.devices.values : []
        for (const d of devices) if (d.type === type) return d
        return null
    }

    function toRows(networks) {
        const out = []
        for (const n of networks) {
            if (!n.name) continue
            out.push({
                ssid: n.name,
                connected: n.connected,
                known: n.known,
                signal: n.signalStrength || 0,
                open: n.security === WifiSecurityType.Open || n.security === WifiSecurityType.Owe,
                enterprise: n.security === WifiSecurityType.WpaEap || n.security === WifiSecurityType.Wpa2Eap
            })
        }
        return out.sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signal - a.signal))
    }

    function run(args, stdin) {
        error = ""
        nmcli.stdinText = stdin || ""
        nmcli.command = ["nmcli"].concat(args)
        nmcli.running = true
    }

    function activate(row) {
        passwordFor = ""
        if (row.connected) return run(["device", "disconnect", wifi.name])
        pendingSsid = row.ssid
        if (row.known) return run(["connection", "up", "id", row.ssid])
        if (row.open) return run(["device", "wifi", "connect", row.ssid])
        // shortcut: no EAP form; new enterprise networks go through nmtui.
        if (row.enterprise) {
            bar.openPanel = null
            return Quickshell.execDetached(["ghostty", "--class=TUI.float", "-e", "nmtui"])
        }
        pendingSsid = ""
        passwordFor = row.ssid
    }

    onOpenChanged: {
        if (wifi) wifi.scannerEnabled = open
        if (!open) { passwordFor = ""; error = "" }
    }

    Process {
        id: nmcli
        property string stdinText: ""
        stdinEnabled: stdinText !== ""
        onStarted: if (stdinText !== "") { write(stdinText + "\n"); stdinText = "" }
        stderr: StdioCollector { id: nmErr }
        onExited: code => {
            if (code !== 0) root.error = nmErr.text.trim().split("\n").pop()
            root.pendingSsid = ""
        }
    }

    Header {
        title: "Wi-Fi"
        showSwitch: true
        checked: Networking.wifiEnabled
        onToggled: root.run(["radio", "wifi", Networking.wifiEnabled ? "off" : "on"])
    }

    ListRow {
        visible: root.wired !== null && root.wired.connected
        glyph: Theme.glyph(0xF0002)
        title: "Ethernet"
        trailing: "Connected"
        highlighted: true
    }

    T {
        visible: root.error !== ""
        text: root.error
        color: Theme.red
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    Repeater {
        model: Networking.wifiEnabled ? root.rows : []

        ColumnLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 4

            ListRow {
                glyph: Theme.wifiGlyph(modelData.signal)
                title: modelData.ssid
                highlighted: modelData.connected
                busy: root.pendingSsid === modelData.ssid
                trailing: modelData.connected ? "Connected"
                    : modelData.known ? "Saved"
                    : modelData.open ? "" : Theme.glyph(0xF033E)
                onClicked: root.activate(modelData)
            }

            Rectangle {
                visible: root.passwordFor === modelData.ssid
                Layout.fillWidth: true
                implicitHeight: 32
                color: Theme.surfaceAlt

                TextInput {
                    id: pw
                    anchors.fill: parent
                    anchors.margins: 8
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    echoMode: TextInput.Password
                    focus: parent.visible
                    onAccepted: {
                        root.pendingSsid = modelData.ssid
                        root.passwordFor = ""
                        // --ask reads the password from stdin, keeping it out of argv.
                        root.run(["--ask", "device", "wifi", "connect", modelData.ssid], text)
                        text = ""
                    }
                    Keys.onEscapePressed: root.passwordFor = ""

                    T {
                        visible: !pw.text
                        text: "Password, then Enter"
                        color: Theme.muted
                    }
                }
            }
        }
    }

    T {
        visible: Networking.wifiEnabled && root.rows.length === 0
        text: "Scanning…"
        color: Theme.muted
    }

    ListRow {
        glyph: Theme.glyph(0xF0493)
        title: "More settings (nmtui)"
        onClicked: {
            root.bar.openPanel = null
            Quickshell.execDetached(["ghostty", "--class=TUI.float", "-e", "nmtui"])
        }
    }
}
