pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// one drawer out at a time; bind keys with `global, aard:<name>`
Singleton {
  id: root

  property string current: ""

  function toggle(name: string): void {
    current = current === name ? "" : name;
  }

  function close(): void {
    current = "";
  }

  GlobalShortcut {
    appid: "aard"
    name: "clipboard"
    description: "clipboard history"
    onPressed: root.toggle("clipboard")
  }

  IpcHandler {
    target: "drawers"
    function toggle(name: string): void { root.toggle(name); }
    function close(): void { root.close(); }
  }
}
