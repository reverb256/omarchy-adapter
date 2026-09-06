import QtQuick
import Quickshell
import Quickshell.Io

// Omarchy Adapter — Vesktop/Vencord service plugin
// Ensures the Omarchy → Vesktop CSS bridge is installed and refreshed.
//
// Install mechanism: a template rendered by Omarchy's theme engine + a
// symlink into Vesktop's themes/ directory. No Vencord plugin required —
// pure CSS. The only Vesktop setting needed is enabling the theme once:
// Settings → Vencord → Themes → "Omarchy Adapter".
//
// This service auto-runs the installer on shell start and on enable.
Item {
    id: root

    property var shell: null
    property var manifest: null

    readonly property string pluginId: (manifest && manifest.id) ? String(manifest.id) : "io.github.jkro.omarchy-adapter"
    readonly property string pluginDir: (manifest && manifest.__sourceDir) ? String(manifest.__sourceDir) : localPath(Qt.resolvedUrl("./"))
    readonly property string installScript: pluginDir + "/install.sh"

    function localPath(url) {
        var v = String(url || "")
        if (v.indexOf("file://") === 0) v = v.slice(7)
        try { return decodeURIComponent(v) } catch (e) { return v }
    }

    // Bounded output capture
    property string installerOutTail: ""
    property string installerErrTail: ""

    function pushTail(buffer, line, maxLines) {
        var lines = (buffer.length ? buffer.split("\n") : [])
        lines.push(line)
        while (lines.length > maxLines) lines.shift()
        return lines.join("\n")
    }

    function ensureInstalled() {
        if (installer.running) return
        installer.command = ["bash", "-c",
          'exec bash "$0" > >(tail -c 8192) 2> >(tail -c 8192)',
          installScript]
        installer.running = true
    }

    Process {
        id: installer
        property string outTail: root.installerOutTail
        property string errTail: root.installerErrTail
        stdout: SplitParser {
            onRead: function(line) {
                root.installerOutTail = root.pushTail(root.installerOutTail, String(line), 8)
            }
        }
        stderr: SplitParser {
            onRead: function(line) {
                root.installerErrTail = root.pushTail(root.installerErrTail, String(line), 8)
            }
        }
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.warn("Omarchy Adapter: install.sh failed (" + exitCode + "): " + root.installerErrTail.trim())
            } else {
                var out = root.installerOutTail.trim()
                if (out.length > 0) console.log("Omarchy Adapter: " + out.split("\n").slice(-2).join(" — "))
            }
        }
    }

    Timer {
        id: startupTimer
        interval: 1500
        repeat: false
        onTriggered: root.ensureInstalled()
    }

    Component.onCompleted: startupTimer.start()
}
