import QtQuick
import Quickshell.Bluetooth
import qs

// paired devices, and nearby ones while the page is open
Page {
  id: page

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool powered: adapter?.enabled ?? false
  readonly property var all: adapter?.devices.values ?? []
  readonly property var paired: all.filter(d => d.paired || d.connected)
    .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
  readonly property var nearby: all.filter(d => !d.paired && !d.connected && d.deviceName !== "")
    .sort((a, b) => a.name.localeCompare(b.name))
    .slice(0, 10)

  function glyph(d): int {
    const i = d.icon ?? "";
    return i.includes("headset") || i.includes("headphone") ? 0xF02CB
      : i.includes("audio") ? 0xF04C3
      : i.includes("mouse") ? 0xF037D
      : i.includes("keyboard") ? 0xF030C
      : i.includes("gaming") ? 0xF0297
      : i.includes("phone") ? 0xF011C
      : i.includes("computer") ? 0xF0322
      : 0xF00AF;
  }

  function discover(): void {
    const want = visible && powered;
    if (adapter && powered && adapter.discovering !== want) adapter.discovering = want;
  }

  title: "bluetooth"
  switchable: adapter !== null
  switchOn: powered
  onSwitched: adapter.enabled = !powered
  onVisibleChanged: discover()
  onPoweredChanged: discover()

  component Device: ListRow {
    id: row
    required property var modelData
    readonly property var d: modelData
    readonly property bool changing: d.pairing || d.state === BluetoothDeviceState.Connecting
      || d.state === BluetoothDeviceState.Disconnecting

    title: d.name
    subtitle: d.pairing ? "pairing…"
      : d.state === BluetoothDeviceState.Connecting ? "connecting…"
      : d.state === BluetoothDeviceState.Disconnecting ? "disconnecting…"
      : d.connected ? "connected" : ""
    trailing: d.connected && d.batteryAvailable ? `${Math.round(d.battery * 100)}%` : ""
    glyph: page.glyph(d)
    active: d.connected
    busy: changing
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
      target: row.d
      function onPairedChanged() {
        if (!row.d.paired) return;
        row.d.trusted = true;
        row.d.connect();
      }
    }
  }

  ListRow {
    visible: !page.powered
    clickable: false
    title: page.adapter ? "bluetooth is off" : "no adapter"
  }

  Caps {
    visible: page.powered && page.paired.length > 0
    text: "devices"
  }

  Repeater {
    model: page.visible && page.powered ? page.paired : []
    Device {}
  }

  Caps {
    visible: page.powered
    text: page.adapter?.discovering ? "nearby · searching" : "nearby"
  }

  Repeater {
    model: page.visible && page.powered ? page.nearby : []
    Device {}
  }
}
