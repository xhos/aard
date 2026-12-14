import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services

// the mixer: devices (the radio picks the default), the apps on each side and
// where they go, and the cards' profiles
Page {
  id: page

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  readonly property var nodes: Pipewire.nodes.values
  readonly property var sinks: devices(false)
  readonly property var sources: devices(true)
  readonly property var playing: streams(PwNodeType.AudioOutStream)
  readonly property var recording: streams(PwNodeType.AudioInStream)

  // the stream or card whose chooser is open
  property var chosen: null

  function label(n): string {
    return n?.description || n?.nickname || n?.name || "";
  }

  function devices(input: bool): var {
    return nodes.filter(n => n.audio && !n.isStream && n.isSink !== input)
      .sort((a, b) => label(a).localeCompare(label(b)));
  }

  // the level meters below are pipewire streams of quickshell's own
  function streams(type): var {
    return nodes.filter(n => n.type === type && !/quickshell/i.test(n.name));
  }

  function setVolume(n, v: real): void {
    if (!n?.audio) return;
    n.audio.muted = false;
    n.audio.volume = v;
  }

  function choose(key): void {
    chosen = chosen === key ? null : key;
  }

  // a stream with no target follows the default
  function route(stream, device): void {
    chosen = null;
    Quickshell.execDetached(device
      ? ["pw-metadata", `${stream.id}`, "target.object", device.name]
      : ["pw-metadata", "-d", `${stream.id}`, "target.object"]);
  }

  title: "sound"
  onVisibleChanged: {
    chosen = null;
    if (visible) Cards.refresh();
  }

  PwObjectTracker {
    objects: page.visible ? page.sinks.concat(page.sources, page.playing, page.recording) : []
  }

  component Device: ListRow {
    required property var modelData
    property bool input: false
    readonly property var audio: modelData.audio
    readonly property bool isDefault: modelData === (input ? page.source : page.sink)

    title: page.label(modelData)
    glyph: audio?.muted ? (input ? 0xF036D : 0xF075F) : (input ? 0xF036C : 0xF04C3)
    glyphAlert: audio?.muted ?? false
    leadToggles: true
    active: isDefault
    mark: "radio"
    selected: isDefault
    volume: audio?.volume ?? 0
    muted: audio?.muted ?? false
    onLeadClicked: if (audio) audio.muted = !audio.muted
    onMoved: v => page.setVolume(modelData, v)
    onClicked: {
      if (input) Pipewire.preferredDefaultAudioSource = modelData;
      else Pipewire.preferredDefaultAudioSink = modelData;
    }
  }

  component Stream: ListRow {
    id: stream
    required property var modelData
    property bool input: false
    readonly property var audio: modelData.audio
    readonly property var props: modelData.properties ?? {}
    readonly property var group: links.linkGroups[0] ?? null
    readonly property var device: group ? (input ? group.source : group.target) : null
    readonly property var fallback: input ? page.source : page.sink
    readonly property bool open: page.chosen === modelData

    title: props["application.name"] || modelData.name
    trailing: device && device !== fallback ? page.label(device) : ""
    icon: Quickshell.iconPath(props["application.icon-name"] || props["application.process.binary"] || "", true)
    glyph: audio?.muted ? (input ? 0xF036D : 0xF075F) : 0xF0387
    glyphAlert: audio?.muted ?? false
    leadToggles: true
    mark: open ? "open" : "chevron"
    volume: audio?.volume ?? 0
    muted: audio?.muted ?? false
    level: input ? -1 : meter.enabled && meter.peak > 0 ? Math.max(0, 1 + Math.log10(meter.peak) / 2.4) : 0
    onLeadClicked: if (audio) audio.muted = !audio.muted
    onMoved: v => page.setVolume(modelData, v)
    onClicked: page.choose(modelData)

    PwNodeLinkTracker {
      id: links
      node: stream.modelData
    }

    PwNodePeakMonitor {
      id: meter
      node: stream.modelData
      // only playback: quickshell's meter trips over mono capture streams
      enabled: page.visible && !stream.muted && !stream.input
    }

    ListRow {
      visible: stream.open
      height: visible ? implicitHeight : 0
      title: stream.input ? "default input" : "default output"
      mark: "radio"
      selected: stream.device === stream.fallback
      onClicked: page.route(stream.modelData, null)
    }

    Repeater {
      model: stream.open ? (stream.input ? page.sources : page.sinks).filter(d => d !== stream.fallback) : []

      ListRow {
        required property var modelData
        title: page.label(modelData)
        mark: "radio"
        selected: modelData === stream.device
        onClicked: page.route(stream.modelData, modelData)
      }
    }
  }

  Caps { text: "output" }

  Repeater {
    model: ScriptModel { values: page.visible ? page.sinks : [] }
    Device {}
  }

  Caps {
    visible: page.playing.length > 0
    text: "playing"
  }

  Repeater {
    model: ScriptModel { values: page.visible ? page.playing : [] }
    Stream {}
  }

  Caps { text: "input" }

  Repeater {
    model: ScriptModel { values: page.visible ? page.sources : [] }
    Device { input: true }
  }

  Caps {
    visible: page.recording.length > 0
    text: "recording"
  }

  Repeater {
    model: ScriptModel { values: page.visible ? page.recording : [] }
    Stream { input: true }
  }

  Caps {
    visible: Cards.cards.length > 0
    text: "profiles"
  }

  Repeater {
    model: page.visible ? Cards.cards : []

    ListRow {
      id: card
      required property var modelData
      readonly property bool open: page.chosen === modelData.id

      title: modelData.name
      subtitle: modelData.profiles.find(p => p.index === modelData.current)?.description ?? ""
      mark: open ? "open" : "chevron"
      onClicked: page.choose(modelData.id)

      Repeater {
        model: card.open ? card.modelData.profiles : []

        ListRow {
          required property var modelData
          title: modelData.description
          mark: "radio"
          selected: modelData.index === card.modelData.current
          onClicked: Cards.setProfile(card.modelData.id, modelData.index)
        }
      }
    }
  }
}
