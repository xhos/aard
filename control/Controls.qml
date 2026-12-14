import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs
import qs.services

// the main view, or one of its pages in its place
Item {
  id: controls

  property string page: ""

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var connected: (adapter?.devices.values ?? []).filter(d => d.connected)
  readonly property Item view: page === "sound" ? sound : page === "bluetooth" ? bluetooth : page === "wifi" ? wifi : main

  function open(name: string): void {
    Drawers.pin();
    page = name;
  }

  function label(n): string {
    return n?.description || n?.nickname || n?.name || "";
  }

  function setVolume(n, v: real): void {
    if (!n?.audio) return;
    n.audio.muted = false;
    n.audio.volume = v;
  }

  height: view.implicitHeight

  PwObjectTracker {
    objects: [controls.sink, controls.source]
  }

  component View: Item {
    property bool shown: false
    property bool home: false
    width: controls.width
    opacity: shown ? 1 : 0
    visible: opacity > 0
    x: shown ? 0 : home ? -20 : 20
    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
  }

  View {
    id: main
    home: true
    shown: controls.page === ""
    implicitHeight: mainRows.implicitHeight

    Column {
      id: mainRows
      width: parent.width

      QuickRow {
        visible: controls.sink !== null
        readonly property var audio: controls.sink?.audio
        on: !!audio && !audio.muted
        glyph: on ? 0xF057E : 0xF075F
        title: controls.label(controls.sink)
        volume: audio?.volume ?? 0
        onToggled: if (audio) audio.muted = !audio.muted
        onMoved: v => controls.setVolume(controls.sink, v)
        onOpened: controls.open("sound")
      }

      QuickRow {
        visible: controls.source !== null
        readonly property var audio: controls.source?.audio
        on: !!audio && !audio.muted
        glyph: on ? 0xF036C : 0xF036D
        title: controls.label(controls.source)
        volume: audio?.volume ?? 0
        onToggled: if (audio) audio.muted = !audio.muted
        onMoved: v => controls.setVolume(controls.source, v)
        onOpened: controls.open("sound")
      }

      QuickRow {
        visible: Iwd.present
        on: Iwd.powered
        glyph: !Iwd.powered ? 0xF092E : Iwd.ssid ? 0xF0928 : 0xF092F
        title: "wi-fi"
        detail: !Iwd.powered ? "off" : Iwd.pending ? "connecting…" : Iwd.ssid || "not connected"
        onToggled: Iwd.setPowered(!Iwd.powered)
        onOpened: controls.open("wifi")
      }

      QuickRow {
        visible: controls.adapter !== null
        on: controls.adapter?.enabled ?? false
        glyph: !on ? 0xF00B2 : controls.connected.length ? 0xF00B1 : 0xF00AF
        title: "bluetooth"
        detail: !on ? "off" : controls.connected.map(d => d.name).join(", ") || "on"
        onToggled: controls.adapter.enabled = !on
        onOpened: controls.open("bluetooth")
      }
    }
  }

  View {
    shown: controls.page === "sound"
    implicitHeight: sound.implicitHeight

    SoundPage {
      id: sound
      width: parent.width
      visible: parent.shown
      onBack: controls.page = ""
    }
  }

  View {
    shown: controls.page === "bluetooth"
    implicitHeight: bluetooth.implicitHeight

    BluetoothPage {
      id: bluetooth
      width: parent.width
      visible: parent.shown
      onBack: controls.page = ""
    }
  }

  View {
    shown: controls.page === "wifi"
    implicitHeight: wifi.implicitHeight

    WifiPage {
      id: wifi
      width: parent.width
      visible: parent.shown
      onBack: controls.page = ""
    }
  }
}
