import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs
import qs.components
import qs.services

Column {
  id: root
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var btConnected: adapter ? adapter.devices.values.filter(d => d.connected) : []

  spacing: 2
  width: Theme.barWidth

  function nudge(node, delta) {
    if (!node?.audio) return;
    node.audio.muted = false;
    node.audio.volume = Math.max(0, Math.min(1, node.audio.volume + (delta > 0 ? 0.02 : -0.02)));
  }

  PwObjectTracker {
    objects: [root.sink, root.source]
  }

  BarItem {
    text: Lang.short
    dim: true
    font.pixelSize: 10
    tip: Lang.layout
  }

  BarIcon {
    glyph: Sys.iface === "" ? 0xF0202 : Sys.wireless ? 0xF05A9 : 0xF0200
    dim: Sys.iface === ""
    tip: Sys.iface === "" ? "disconnected" : `${Sys.ip}\n${Sys.iface}`
    onClicked: Config.popup("impala")
  }

  BarIcon {
    glyph: !root.adapter?.enabled ? 0xF00B2 : root.btConnected.length > 0 ? 0xF00B1 : 0xF00AF
    dim: !root.adapter?.enabled || root.btConnected.length === 0
    tip: !root.adapter ? "no adapter"
      : root.btConnected.length > 0
        ? root.btConnected.map(d => d.batteryAvailable ? `${d.name} ${Math.round(d.battery * 100)}%` : d.name).join("\n")
        : `${root.adapter.name}\n${root.adapter.enabled ? "on" : "off"}`
    onClicked: m => m.button === Qt.RightButton
      ? (root.adapter && (root.adapter.enabled = !root.adapter.enabled))
      : Config.popup("bluetui")
  }

  BarIcon {
    id: mic
    readonly property var audio: root.source?.audio
    glyph: !audio || audio.muted ? 0xF036D : 0xF036C
    dim: !audio || audio.muted
    tip: audio ? `mic ${Math.round(audio.volume * 100)}%\n${root.source.description}` : ""
    onClicked: m => m.button === Qt.RightButton ? Config.popup("wiremix")
      : audio && (audio.muted = !audio.muted)
    onScrolled: d => root.nudge(root.source, d)
  }

  BarIcon {
    id: vol
    readonly property var audio: root.sink?.audio
    glyph: !audio || audio.muted ? 0xF075F : 0xF057E
    dim: !audio || audio.muted
    tip: audio ? `vol ${Math.round(audio.volume * 100)}%\n${root.sink.description}` : ""
    onClicked: m => m.button === Qt.RightButton ? Config.popup("wiremix")
      : audio && (audio.muted = !audio.muted)
    onScrolled: d => root.nudge(root.sink, d)
  }

  VDots {
    value: vol.audio && !vol.audio.muted ? vol.audio.volume : 0
    color: vol.hovered ? Theme.fg : Theme.text
  }
}
