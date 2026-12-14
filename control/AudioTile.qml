import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services

// the default sink (or source) up top; folded out, a mixer: every device, every
// app playing (or recording) and where it goes, and the cards' profiles
Tile {
  id: tile

  property bool input: false
  readonly property var node: input ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
  readonly property var audio: node?.audio ?? null
  readonly property real volume: audio?.volume ?? 0
  readonly property int deviceGlyph: input ? 0xF036C : 0xF04C3
  readonly property var devices: Pipewire.nodes.values
    .filter(n => n.audio && !n.isStream && n.isSink !== input)
    .sort((a, b) => label(a).localeCompare(label(b)))
  // the level meters below are pipewire streams of quickshell's own
  readonly property var streams: Pipewire.nodes.values
    .filter(n => n.type === (input ? PwNodeType.AudioInStream : PwNodeType.AudioOutStream) && !/quickshell/i.test(n.name))

  // the stream or card whose chooser is open
  property var chosen: null

  function label(n): string {
    return n?.description || n?.nickname || n?.name || "";
  }

  function setDefault(n): void {
    if (input) Pipewire.preferredDefaultAudioSource = n;
    else Pipewire.preferredDefaultAudioSink = n;
  }

  // a stream with no target set follows the default
  function route(stream, device): void {
    chosen = null;
    Quickshell.execDetached(device
      ? ["pw-metadata", `${stream.id}`, "target.object", device.name]
      : ["pw-metadata", "-d", `${stream.id}`, "target.object"]);
  }

  visible: node !== null
  on: !!audio && !audio.muted
  glyph: input ? (on ? 0xF036C : 0xF036D) : (on ? 0xF057E : 0xF075F)
  title: label(node)
  maxFold: 520
  onGlyphClicked: if (audio) audio.muted = !audio.muted
  onExpandedChanged: {
    chosen = null;
    if (expanded && !input) Cards.refresh();
  }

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
    objects: tile.expanded ? tile.devices.concat(tile.streams) : [tile.node]
  }

  Section {
    text: "devices"
  }

  Repeater {
    model: ScriptModel { values: tile.expanded ? tile.devices : [] }

    MixRow {
      required property var modelData
      node: modelData
      glyph: tile.deviceGlyph
      mutedGlyph: tile.input ? 0xF036D : 0xF075F
      marked: modelData === tile.node
      onTitleClicked: tile.setDefault(modelData)
    }
  }

  Section {
    visible: tile.streams.length > 0
    text: tile.input ? "recording" : "playing"
  }

  Repeater {
    model: ScriptModel { values: tile.expanded ? tile.streams : [] }

    MixRow {
      id: stream
      required property var modelData
      readonly property var props: modelData.properties ?? {}
      readonly property var group: links.linkGroups[0] ?? null
      readonly property var device: group ? (tile.input ? group.source : group.target) : null

      node: modelData
      title: props["application.name"] || modelData.name
      subtitle: device && device !== tile.node ? `on ${tile.label(device)}` : props["media.name"] ?? ""
      icon: Quickshell.iconPath(props["application.icon-name"] || props["application.process.binary"] || "", true)
      glyph: tile.input ? 0xF036C : 0xF0387
      mutedGlyph: tile.input ? 0xF036D : 0xF075F
      open: tile.chosen === modelData
      onTitleClicked: tile.chosen = open ? null : modelData

      PwNodeLinkTracker {
        id: links
        node: stream.modelData
      }

      Entry {
        text: "follow default"
        active: stream.device === tile.node
        onClicked: tile.route(stream.modelData, null)
      }

      Repeater {
        model: tile.devices

        Entry {
          required property var modelData
          visible: modelData !== tile.node
          text: tile.label(modelData)
          active: modelData === stream.device
          onClicked: tile.route(stream.modelData, modelData)
        }
      }
    }
  }

  Section {
    visible: !tile.input && Cards.cards.length > 0
    text: "cards"
  }

  Repeater {
    model: tile.expanded && !tile.input ? Cards.cards : []

    Column {
      id: card
      required property var modelData
      readonly property bool open: tile.chosen === modelData.id
      width: parent.width

      Entry {
        text: card.modelData.name
        detail: card.modelData.profiles.find(p => p.index === card.modelData.current)?.description ?? ""
        active: card.open
        onClicked: tile.chosen = card.open ? null : card.modelData.id
      }

      Repeater {
        model: card.open ? card.modelData.profiles : []

        Entry {
          required property var modelData
          x: 24
          width: card.width - 24
          text: modelData.description
          active: modelData.index === card.modelData.current
          onClicked: Cards.setProfile(card.modelData.id, modelData.index)
        }
      }
    }
  }
}
