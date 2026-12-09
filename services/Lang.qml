pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
  id: root

  property string layout: ""
  readonly property string short: {
    const known = { English: "en", Russian: "ru", Japanese: "ja", German: "de" };
    for (const k in known)
      if (layout.startsWith(k)) return known[k];
    return layout.slice(0, 2).toLowerCase();
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "activelayout")
        root.layout = event.data.split(",").slice(1).join(",");
    }
  }

  Process {
    running: true
    command: ["hyprctl", "devices", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const kb = JSON.parse(text).keyboards;
          root.layout = (kb.find(k => k.main) ?? kb[0])?.active_keymap ?? "";
        } catch (e) {}
      }
    }
  }
}
