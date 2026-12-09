pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
  id: root

  readonly property int historyLength: 64

  property string hostname: ""
  property real cpu: 0
  property real ram: 0
  property real ramUsed: 0
  property real ramTotal: 0
  property real disk: 0
  property real uptime: 0

  property bool hasGpu: false
  property real gpu: 0
  property real vram: 0
  property int gpuTemp: 0

  property string iface: ""
  property bool wireless: false
  property string ip: ""
  property real rx: 0
  property real tx: 0
  property var rxHistory: new Array(historyLength).fill(0)
  property var txHistory: new Array(historyLength).fill(0)

  property var _cpu: null
  property var _net: null

  function fmtRate(b) {
    if (b < 1024) return `${b.toFixed(0)} B/s`;
    if (b < 1024 * 1024) return `${(b / 1024).toFixed(1)} KB/s`;
    return `${(b / 1024 / 1024).toFixed(1)} MB/s`;
  }

  function fmtUptime(s) {
    const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
    return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${m}m` : `${m}m`;
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      stat.reload();
      mem.reload();
      up.reload();
      if (root.iface !== "") {
        rxFile.reload();
        txFile.reload();
      }
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      route.reload();
      wifi.reload();
      ipProc.running = true;
    }
  }

  Timer {
    interval: 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: df.running = true
  }

  FileView {
    id: stat
    path: "/proc/stat"
    onLoaded: {
      const f = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
      const idle = f[3] + f[4];
      const total = f.reduce((a, b) => a + b, 0);
      if (root._cpu) {
        const dt = total - root._cpu.total;
        if (dt > 0) root.cpu = 1 - (idle - root._cpu.idle) / dt;
      }
      root._cpu = { idle, total };
    }
  }

  FileView {
    id: mem
    path: "/proc/meminfo"
    onLoaded: {
      const kv = {};
      for (const l of text().split("\n")) {
        const m = l.match(/^(\w+):\s+(\d+)/);
        if (m) kv[m[1]] = Number(m[2]);
      }
      root.ramTotal = kv.MemTotal * 1024;
      root.ramUsed = (kv.MemTotal - kv.MemAvailable) * 1024;
      root.ram = root.ramUsed / root.ramTotal;
    }
  }

  FileView {
    path: "/proc/sys/kernel/hostname"
    onLoaded: root.hostname = text().trim()
  }

  FileView {
    id: up
    path: "/proc/uptime"
    onLoaded: root.uptime = Number(text().split(" ")[0])
  }

  FileView {
    id: route
    path: "/proc/net/route"
    onLoaded: {
      let best = null;
      for (const l of text().split("\n").slice(1)) {
        const f = l.trim().split(/\s+/);
        if (f.length < 7 || f[1] !== "00000000") continue;
        const metric = Number(f[6]);
        if (!best || metric < best.metric) best = { iface: f[0], metric };
      }
      const next = best ? best.iface : "";
      if (next !== root.iface) {
        root._net = null;
        root.iface = next;
      }
    }
  }

  FileView {
    id: wifi
    path: "/proc/net/wireless"
    onLoaded: root.wireless = root.iface !== "" && text().includes(` ${root.iface}:`)
  }

  FileView {
    id: rxFile
    blockLoading: true
    path: root.iface ? `/sys/class/net/${root.iface}/statistics/rx_bytes` : ""
  }

  FileView {
    id: txFile
    path: root.iface ? `/sys/class/net/${root.iface}/statistics/tx_bytes` : ""
    onLoaded: {
      const now = Date.now(), r = Number(rxFile.text()), t = Number(text());
      if (root._net) {
        const dt = (now - root._net.at) / 1000;
        root.rx = Math.max(0, (r - root._net.rx) / dt);
        root.tx = Math.max(0, (t - root._net.tx) / dt);
        root.rxHistory = root.rxHistory.slice(1).concat([root.rx]);
        root.txHistory = root.txHistory.slice(1).concat([root.tx]);
      }
      root._net = { at: now, rx: r, tx: t };
    }
  }

  Process {
    id: ipProc
    command: ["ip", "-j", "-4", "addr", "show", "dev", root.iface || "lo"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.ip = JSON.parse(text)[0]?.addr_info?.[0]?.local ?? "";
        } catch (e) {
          root.ip = "";
        }
      }
    }
  }

  Process {
    id: df
    command: ["sh", "-c", `p=${Config.diskPath}; [ -d "$p" ] || p=/; df -B1 --output=size,used "$p" | tail -1`]
    stdout: StdioCollector {
      onStreamFinished: {
        const [size, used] = text.trim().split(/\s+/).map(Number);
        if (size > 0) root.disk = used / size;
      }
    }
  }

  Process {
    running: true
    command: ["nvidia-smi", "--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu",
      "--format=csv,noheader,nounits", "-l", "2"]
    stdout: SplitParser {
      onRead: line => {
        const [util, used, total, temp] = line.split(",").map(s => Number(s.trim()));
        if (isNaN(util)) return;
        root.hasGpu = true;
        root.gpu = util / 100;
        root.vram = used / total;
        root.gpuTemp = temp;
      }
    }
  }
}
