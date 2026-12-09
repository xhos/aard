pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property bool running: false
  property string state: "…"
  property string self: ""
  property string ip: ""
  property int online: 0
  property int total: 0
  property var servers: []

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: proc.running = true
  }

  Process {
    id: proc
    command: ["tailscale", "status", "--json"]
    stdout: StdioCollector {
      onStreamFinished: {
        let s;
        try {
          s = JSON.parse(text);
        } catch (e) {
          root.running = false;
          root.state = "Unavailable";
          return;
        }
        root.running = s.BackendState === "Running";
        root.state = root.running ? "Connected" : (s.BackendState || "Stopped");
        root.self = s.Self?.HostName ?? "";
        root.ip = s.Self?.TailscaleIPs?.[0] ?? "";
        const peers = Object.values(s.Peer ?? {});
        root.total = peers.length;
        root.online = peers.filter(p => p.Online).length;
        root.servers = peers
          .filter(p => (p.Tags ?? []).includes("tag:server"))
          .map(p => ({ name: p.HostName, online: p.Online }))
          .sort((a, b) => a.name.localeCompare(b.name));
      }
    }
  }
}
