pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs

Singleton {
  id: root

  property int gapsOut: 10
  property int rounding: 15
  property int borderSize: 1
  property real roundingPower: 2

  readonly property int frameRadius: gapsOut + rounding + borderSize

  function refresh() {
    proc.running = true;
  }

  function covered(x, y, width, height): bool {
    const monitor = Hyprland.monitors.values.find(m => m.name === Theme.mainOutput);
    const overlap = (from, size, at, length) => Math.max(0, Math.min(from + size, at + length) - Math.max(from, at));
    const hidden = Hyprland.toplevels.values
      .filter(t => t.monitor === monitor && t.workspace?.active && t.lastIpcObject.at)
      .reduce((sum, { lastIpcObject: { at, size } }) =>
        sum + overlap(x + monitor.x, width, at[0], size[0]) * overlap(y + monitor.y, height, at[1], size[1]), 0);
    return hidden > width * height * 0.9;
  }

  Component.onCompleted: {
    refresh();
    Hyprland.refreshToplevels();
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "configreloaded") root.refresh();
      if (/^(openwindow|closewindow|movewindow|workspace|fullscreen|changefloatingmode)$/.test(event.name)) Hyprland.refreshToplevels();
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
