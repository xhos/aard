import QtQuick
import Quickshell.Bluetooth
import qs

// power, what's connected, and paired devices (plus nearby ones while folded out)
Tile {
  id: tile

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool enabled: adapter?.enabled ?? false
  readonly property var all: adapter?.devices.values ?? []
  readonly property var connected: all.filter(d => d.connected)
  readonly property var devices: all
    .filter(d => d.paired || d.connected || adapter.discovering && d.deviceName !== "")
    .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
    .slice(0, 12)

  function battery(d): string {
    return d.batteryAvailable ? `${Math.round(d.battery * 100)}%` : "";
  }

  function discover(): void {
    if (adapter && enabled && adapter.discovering !== expanded) adapter.discovering = expanded;
  }

  visible: adapter !== null
  on: enabled
  glyph: !enabled ? 0xF00B2 : connected.length ? 0xF00B1 : 0xF00AF
  title: connected.length ? connected.map(d => d.name).join(", ") : "bluetooth"
  detail: !enabled ? "off"
    : connected.length ? (battery(connected[0]) || "connected")
    : adapter.discovering ? "searching" : "on"
  expandable: enabled
  onGlyphClicked: adapter.enabled = !enabled
  onExpandedChanged: discover()
  onEnabledChanged: discover()

  Repeater {
    model: tile.expanded ? tile.devices : []

    Entry {
      id: entry
      required property var modelData
      readonly property var d: modelData

      text: d.name
      detail: d.connected ? tile.battery(d) : d.paired ? "" : "pair"
      active: d.connected
      busy: d.pairing || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting
      onClicked: m => {
        if (m.button !== Qt.LeftButton) {
          if (d.paired) d.forget();
        } else if (d.connected) {
          d.disconnect();
        } else if (d.paired) {
          d.connect();
        } else {
          d.pair();
        }
      }

      // a new pairing is trusted and joined straight away
      Connections {
        target: entry.d
        function onPairedChanged() {
          if (!entry.d.paired) return;
          entry.d.trusted = true;
          entry.d.connect();
        }
      }
    }
  }
}
