pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// sound cards and their profiles; pipewire's qml api has no devices, so pw-dump,
// read only when asked
Singleton {
  id: root

  property var cards: []   // { id, name, current, profiles: [{ index, description }] }

  function refresh(): void {
    if (!dump.running) dump.running = true;
  }

  function setProfile(card: int, index: int): void {
    cards = cards.map(c => c.id === card ? Object.assign({}, c, { current: index }) : c);
    set.command = ["wpctl", "set-profile", `${card}`, `${index}`];
    set.running = true;
  }

  Process {
    id: dump
    command: ["pw-dump"]
    stdout: StdioCollector {
      onStreamFinished: {
        let all;
        try {
          all = JSON.parse(text);
        } catch (e) {
          return;
        }
        root.cards = all
          .filter(o => o.type === "PipeWire:Interface:Device" && o.info?.props?.["media.class"] === "Audio/Device")
          .map(o => ({
            id: o.id,
            name: o.info.props["device.description"] || o.info.props["device.nick"] || o.info.props["device.name"],
            current: o.info.params?.Profile?.[0]?.index ?? -1,
            profiles: (o.info.params?.EnumProfile ?? [])
              .filter(p => p.available !== "no")
              .map(p => ({ index: p.index, description: p.description || p.name }))
          }))
          .sort((a, b) => a.name.localeCompare(b.name));
      }
    }
  }

  Process {
    id: set
    onExited: settle.restart()
  }

  // the new profile's nodes take a moment to show up
  Timer {
    id: settle
    interval: 400
    onTriggered: root.refresh()
  }
}
