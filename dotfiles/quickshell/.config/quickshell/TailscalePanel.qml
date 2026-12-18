import QtQuick
import QtQuick.Layouts
import Quickshell

// Tailscale panel: on/off, this machine, and online peers. Click a row to copy
// its IPv4, the send button Taildrops files picked with fzf.
Popup {
    id: root
    contentWidth: 340
    required property var service

    readonly property var status: service.status
    readonly property var self: status ? status.Self : null
    // Plain values only, like the other panels.
    readonly property var peers: status && status.Peer && service.up ? toRows(Object.values(status.Peer)) : []
    property string copied: ""

    function toRows(peers) {
        return peers
            .filter(p => p.Online)
            .map(p => ({
                name: p.HostName,
                os: p.OS,
                ip: ipv4(p),
                // 1 is "available"; other values mean Taildrop would refuse.
                taildrop: p.TaildropTarget === 1
            }))
            .sort((a, b) => a.name.localeCompare(b.name))
    }

    function ipv4(node) {
        return (node.TailscaleIPs || []).find(ip => ip.startsWith("100.")) || ""
    }

    function osGlyph(os) {
        const icons = { linux: 0xF033D, macOS: 0xF0035, iOS: 0xF0035, android: 0xF0032, windows: 0xF05B3 }
        return Theme.glyph(icons[os] || 0xF0379)
    }

    function copy(ip) {
        Quickshell.execDetached(["wl-copy", ip])
        copied = ip
        copiedReset.restart()
    }

    function send(row) {
        bar.openPanel = null
        Quickshell.execDetached(["ghostty", "--class=TUI.float", "-e", "bash", "-c", `
            cd ~
            mapfile -t files < <(fzf -m --prompt="Send to $1 (tab to pick several) > ")
            (( \${#files[@]} )) || exit 0
            if out=$(tailscale file cp -- "\${files[@]}" "$2:" 2>&1); then
                notify-send "Sent to $1" "\${#files[@]} file(s)"
            else
                notify-send -u critical "Sending to $1 failed" "$out"
            fi`, "bash", row.name, row.ip])
    }

    Timer {
        id: copiedReset
        interval: 1500
        onTriggered: root.copied = ""
    }

    Header {
        title: "Tailscale"
        showSwitch: true
        checked: root.service.up
        onToggled: root.service.toggleUp()
    }

    ListRow {
        visible: root.self !== null && root.service.up
        glyph: root.osGlyph(root.self ? root.self.OS : "")
        title: root.self ? root.self.HostName : ""
        trailing: root.self && root.copied === root.ipv4(root.self) ? "Copied" : root.self ? root.ipv4(root.self) : ""
        highlighted: true
        onClicked: root.copy(root.ipv4(root.self))
    }

    T {
        visible: !root.service.up
        text: root.status ? root.status.BackendState : "Tailscale not running"
        color: Theme.muted
    }

    SectionLabel {
        visible: root.peers.length > 0
        text: "Machines"
    }

    Repeater {
        model: root.peers

        RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 4

            ListRow {
                glyph: root.osGlyph(modelData.os)
                title: modelData.name
                trailing: root.copied === modelData.ip ? "Copied" : modelData.ip
                onClicked: root.copy(modelData.ip)
            }

            BarIcon {
                visible: modelData.taildrop
                text: Theme.glyph(0xF048A)
                height: 34
                width: 28
                onClicked: root.send(modelData)
            }
        }
    }
}
