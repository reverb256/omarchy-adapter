import QtQuick
import Quickshell
import Quickshell.Io

// Omarchy Adapter — Vesktop/Vencord service plugin
// Ensures the Omarchy → Vesktop CSS bridge is installed and refreshed.
//
// This service does NOT auto-run the installer on activation (read-only requirement).
// The user must run the installer manually once after enabling the plugin:
//   omarchy plugin enable io.github.reverb256.omarchy-adapter
//   ~/.config/omarchy/plugins/io.github.reverb256.omarchy-adapter/install.sh
//
// After that, the hook will run on every theme change.

Item {
    id: root

    property var shell: null
    property var manifest: null

    readonly property string pluginId: (manifest && manifest.id) ? String(manifest.id) : "io.github.reverb256.omarchy-adapter"
    readonly property string pluginDir: (manifest && manifest.__sourceDir) ? String(manifest.__sourceDir) : localPath(Qt.resolvedUrl("./"))
    readonly property string installScript: pluginDir + "/install.sh"

    function localPath(url) {
        var v = String(url || "")
        if (v.indexOf("file://") === 0) v = v.slice(7)
        try { return decodeURIComponent(v) } catch (e) { return v }
    }

    // Bounded output capture (kept for if user runs installer manually)
    property string installerOutTail: ""
    property string installerErrTail: ""

    function pushTail(buffer, line, maxLines) {
        var lines = (buffer.length ? buffer.split("\n") : [])
        lines.push(line)
        while (lines.length > maxLines) lines.shift()
        return lines.join("\n")
    }

    // This function is left for if the user wants to call it manually
    // e.g., via a DBus signal or a custom command, but not auto-activated.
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

    // No auto-activation: Component.onCompleted is intentionally empty to satisfy read-only activation requirement.
    // The installer must be run manually by the user after enabling the plugin.
}