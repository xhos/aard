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
    visible: Lang.short !== "" && Lang.short !== "en"
    text: Lang.short
    font.family: Theme.ui
    font.pixelSize: 11
    tip: Lang.layout
  }

  BarIcon {
    visible: Sys.iface === ""
    glyph: 0xF0202
    tint: Theme.urgent
    tip: "disconnected"
    onClicked: Config.popup("impala")
  }

  BarIcon {
    visible: root.btConnected.length > 0
    glyph: 0xF00B1
    tip: root.btConnected.map(d => d.batteryAvailable ? `${d.name} ${Math.round(d.battery * 100)}%` : d.name).join("\n")
    onClicked: m => m.button === Qt.RightButton
      ? (root.adapter.enabled = false)
      : Config.popup("bluetui")
  }

  BarIcon {
    readonly property var audio: root.source?.audio
    visible: audio?.muted ?? false
    glyph: 0xF036D
    tint: Theme.urgent
    tip: "mic muted"
    onClicked: m => m.button === Qt.RightButton ? Config.popup("wiremix") : (audio.muted = false)
  }

  BarIcon {
    id: vol
    readonly property var audio: root.sink?.audio
    glyph: !audio || audio.muted ? 0xF075F : 0xF057E
    dim: !audio || audio.muted
    tip: audio ? `${Math.round(audio.volume * 100)}%  ${root.sink.description}` : ""
    onClicked: m => m.button === Qt.RightButton ? Config.popup("wiremix")
      : audio && (audio.muted = !audio.muted)
    onScrolled: d => {
      root.nudge(root.sink, d);
      levelTimer.restart();
    }

    Timer {
      id: levelTimer
      interval: 1200
    }
  }

  Item {
    width: Theme.barWidth
    height: levelTimer.running ? level.implicitHeight + 6 : 0
    clip: true
    Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    VDots {
      id: level
      anchors.top: parent.top
      value: vol.audio && !vol.audio.muted ? vol.audio.volume : 0
    }
  }
}
