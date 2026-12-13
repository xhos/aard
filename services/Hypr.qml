pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
  id: root

  property int gapsOut: 10
  property int rounding: 15
  property int borderSize: 1
  property real roundingPower: 2

  // concentric with window corners
  readonly property int frameRadius: gapsOut + rounding + borderSize

  function refresh() {
    proc.running = true;
  }

  Component.onCompleted: refresh()

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "configreloaded") root.refresh();
    }
  }

  Process {
    id: proc
    command: ["sh", "-c", "for o in general:gaps_out decoration:rounding general:border_size decoration:rounding_power; do hyprctl -j getoption $o | tr -d '\\n'; echo; done"]
    stdout: StdioCollector {
      onStreamFinished: {
        const [gaps, rounding, border, power] = text.trim().split("\n").map(l => {
          try { return JSON.parse(l); } catch (e) { return {}; }
        });
        const g = Number((gaps.css ?? `${gaps.int ?? ""}`).trim().split(/\s+/)[0]);
        if (!isNaN(g)) root.gapsOut = g;
        if (rounding.int !== undefined) root.rounding = rounding.int;
        if (border.int !== undefined) root.borderSize = border.int;
        if (power.float !== undefined) root.roundingPower = power.float;
      }
    }
  }
}
