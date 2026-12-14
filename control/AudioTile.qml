import QtQuick
import Quickshell.Services.Pipewire
import qs

// the default sink (or source): mute, level, and which device it is
Tile {
  id: tile

  property bool input: false
  readonly property var node: input ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
  readonly property var audio: node?.audio ?? null
  readonly property real volume: audio?.volume ?? 0
  readonly property var devices: Pipewire.nodes.values
    .filter(n => n.audio && !n.isStream && n.isSink !== input)
    .sort((a, b) => label(a).localeCompare(label(b)))

  function label(n): string {
    return n?.description || n?.nickname || n?.name || "";
  }

  visible: node !== null
  on: !!audio && !audio.muted
  glyph: input ? (on ? 0xF036C : 0xF036D) : (on ? 0xF057E : 0xF075F)
  title: label(node)
  expandable: devices.length > 1
  onGlyphClicked: if (audio) audio.muted = !audio.muted

  middle: Item {
    width: parent.width
    height: 14

    DotSlider {
      width: parent.width - 32
      height: parent.height
      value: tile.volume
      dim: !tile.on
      onMoved: v => {
        if (!tile.audio) return;
        tile.audio.muted = false;
        tile.audio.volume = v;
      }
    }

    Text {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: Math.round(tile.volume * 100)
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 11
    }
  }

  PwObjectTracker {
    objects: [tile.node]
  }

  Repeater {
    model: tile.expanded ? tile.devices : []

    Entry {
      required property var modelData
      text: tile.label(modelData)
      active: modelData === tile.node
      onClicked: {
        if (tile.input) Pipewire.preferredDefaultAudioSource = modelData;
        else Pipewire.preferredDefaultAudioSink = modelData;
      }
    }
  }
}
