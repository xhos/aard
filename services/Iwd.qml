pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// wi-fi through iwd's d-bus api, read only while the control center is open
Singleton {
  id: root

  readonly property bool watch: Drawers.current === "control"

  property bool present: false
  property string device: ""     // device object, which is also its station
  property string iface: ""
  property bool powered: false
  property string state: ""      // connected, connecting, disconnected, roaming
  property string ssid: ""
  property var networks: []      // { path, name, type, known, connected, level 1-4 }
  property string pending: ""    // being joined
  property string askPassword: ""
  property string error: ""

  property var _found: ({})

  function refresh(): void {
    if (!objects.running) objects.running = true;
  }

  function bus(args: var): var {
    return ["busctl", "--system", "--timeout=40"].concat(args);
  }

  function run(args: var): void {
    act.exec(bus(args));
  }

  function setPowered(on: bool): void {
    powered = on;
    run(["set-property", "net.connman.iwd", device, "net.connman.iwd.Device", "Powered", "b", `${on}`]);
  }

  function scan(): void {
    if (state) run(["call", "net.connman.iwd", device, "net.connman.iwd.Station", "Scan"]);
  }

  function disconnect(): void {
    run(["call", "net.connman.iwd", device, "net.connman.iwd.Station", "Disconnect"]);
  }

  function forget(net: var): void {
    if (net.known) run(["call", "net.connman.iwd", net.known, "net.connman.iwd.KnownNetwork", "Forget"]);
  }

  function connect(net: var, password: string): void {
    error = "";
    if (net.connected || join.running) return;
    const secured = net.type === "psk" || net.type === "wep";
    if (net.type === "8021x" && !net.known) {
      error = "enterprise networks need iwctl";
      return;
    }
    if (secured && !net.known && !password) {
      askPassword = net.name;
      Drawers.pin();
      return;
    }
    askPassword = "";
    pending = net.name;
    join.net = net;
    join.password = !!password;
    // a known or open network connects over d-bus; a new key needs an agent, which iwctl is
    join.command = password
      ? ["iwctl", "--passphrase", password, "station", iface, "connect", net.name]
      : bus(["call", "net.connman.iwd", net.path, "net.connman.iwd.Network", "Connect"]);
    join.running = true;
  }

  function level(dbm: real): int {
    return dbm >= -60 ? 4 : dbm >= -67 ? 3 : dbm >= -75 ? 2 : 1;
  }

  onWatchChanged: {
    if (watch) {
      refresh();
      return;
    }
    askPassword = "";
    error = "";
  }

  Component.onCompleted: refresh()

  Timer {
    interval: 4000
    running: root.watch && root.present
    repeat: true
    onTriggered: root.refresh()
  }

  Process {
    id: objects
    command: root.bus(["--json=short", "call", "net.connman.iwd", "/", "org.freedesktop.DBus.ObjectManager", "GetManagedObjects"])
    stdout: StdioCollector {
      onStreamFinished: {
        let all;
        try {
          all = JSON.parse(text).data[0];
        } catch (e) {
          root.present = false;
          return;
        }
        const v = (o, k) => o?.[k]?.data;
        const path = Object.keys(all).find(p => all[p]["net.connman.iwd.Device"]) ?? "";
        const dev = all[path]?.["net.connman.iwd.Device"];
        const st = all[path]?.["net.connman.iwd.Station"];

        root.present = path !== "";
        root.device = path;
        root.iface = v(dev, "Name") ?? "";
        root.powered = v(dev, "Powered") ?? false;
        root.state = v(st, "State") ?? "";

        const found = {};
        for (const [p, ifaces] of Object.entries(all)) {
          const n = ifaces["net.connman.iwd.Network"];
          if (n && v(n, "Device") === path)
            found[p] = { path: p, name: v(n, "Name"), type: v(n, "Type"), known: v(n, "KnownNetwork") ?? "", connected: v(n, "Connected") ?? false, level: 1 };
        }
        root.ssid = found[v(st, "ConnectedNetwork")]?.name ?? "";
        root._found = found;

        if (root.watch && st) ordered.running = true;
        else root.networks = [];
      }
    }
  }

  Process {
    id: ordered
    command: root.bus(["--json=short", "call", "net.connman.iwd", root.device, "net.connman.iwd.Station", "GetOrderedNetworks"])
    stdout: StdioCollector {
      onStreamFinished: {
        let order = [];
        try {
          order = JSON.parse(text).data[0];
        } catch (e) {}
        const found = root._found, list = [];
        for (const [p, dbm] of order) {
          if (!found[p]) continue;
          found[p].level = root.level(dbm / 100);
          list.push(found[p]);
        }
        root.networks = list.sort((a, b) => b.connected - a.connected);
      }
    }
  }

  Process {
    id: act
    property var queue: []

    function exec(cmd: var): void {
      if (running) {
        queue = queue.concat([cmd]);
        return;
      }
      command = cmd;
      running = true;
    }

    onExited: {
      if (queue.length) {
        command = queue[0];
        queue = queue.slice(1);
        running = true;
      }
      root.refresh();
    }
  }

  Process {
    id: join
    property var net: null
    property bool password: false

    onExited: code => {
      root.pending = "";
      if (code !== 0) {
        root.error = `couldn't join ${net.name}`;
        if (password) root.askPassword = net.name;
      }
      root.refresh();
    }
  }
}
