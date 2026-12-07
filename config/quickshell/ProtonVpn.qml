pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "VpnStatus.js" as StatusParser

Singleton {
    id: root
    property var status: ({ state: "unknown", server: "", load: "", protocol: "" })
    property int generation: 0
    property string actionName: ""
    property string actionMessage: ""
    readonly property bool busy: action.running
    readonly property bool connected: status.state === "connected"
    readonly property string label: connected ? "VPN" : status.state === "disconnected" ? "VPN off" : "VPN ?"
    readonly property string heading: connected ? "Proton VPN · Connected"
        : status.state === "disconnected" ? "Proton VPN · Disconnected" : "Proton VPN · Status unavailable"
    readonly property string details: connected
        ? [status.server, [status.protocol, status.load ? "Server load " + status.load : ""].filter(x => x.length).join(" · ")].filter(x => x.length).join("\n")
        : status.state === "disconnected" ? "Connect to the fastest available server."
        : "Could not read connection status. Check protonvpn status in a terminal."

    function refresh() {
        if (!query.running && !root.busy) {
            query.generation = root.generation;
            query.running = true;
        }
    }

    function runAction(name) {
        if (root.busy || (name !== "connect" && name !== "disconnect")) return;
        root.generation++;
        root.actionName = name;
        root.actionMessage = "";
        action.command = ["timeout", "-k", "2s", "120s", "env", "LC_ALL=C", "protonvpn", name];
        action.running = true;
    }

    Process {
        id: action
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: function(code, exitStatus) {
            root.actionMessage = code === 0 ? "Command completed; checking connection…"
                : code === 124 || code === 137 ? "Command timed out. Checking connection; you can also run protonvpn status."
                : "Command failed. Run protonvpn " + root.actionName + " in a terminal for details.";
            root.status = ({ state: "unknown", server: "", load: "", protocol: "" });
            root.refresh();
        }
    }

    // Status is always confirmed by the CLI, never inferred from a button click.
    Process {
        id: query
        property int generation: -1
        command: ["timeout", "-k", "2s", "8s", "env", "LC_ALL=C", "protonvpn", "status"]
        stdout: StdioCollector { id: output }
        stderr: StdioCollector {}
        onExited: function(code, exitStatus) {
            if (query.generation !== root.generation) {
                root.refresh();
                return;
            }
            root.status = StatusParser.parse(output.text, code);
            if (code === 0 && root.actionMessage === "Command completed; checking connection…")
                root.actionMessage = "";
        }
    }
    Timer {
        interval: ShellState.panel === "network" ? 5000 : 30000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }
    Connections {
        target: ShellState
        function onPanelChanged() {
            if (ShellState.panel === "network") root.refresh();
        }
    }
    Component.onCompleted: refresh()
}
