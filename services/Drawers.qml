pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
  id: root

  property string current: ""
  property bool hover: false
  property bool hot: false

  function toggle(name: string): void {
    if (current === name && hover) {
      hover = false;
      return;
    }
    current = current === name ? "" : name;
    hover = false;
  }

  function hoverOpen(name: string): void {
    if (current !== "") return;
    current = name;
    hover = true;
  }

  function pin(): void {
    hover = false;
  }

  function close(): void {
    current = "";
    hover = false;
  }

  GlobalShortcut {
    appid: "aard"
    name: "clipboard"
    description: "clipboard history"
    onPressed: root.toggle("clipboard")
  }

  GlobalShortcut {
    appid: "aard"
    name: "control"
    description: "control center"
    onPressed: root.toggle("control")
  }

  IpcHandler {
    target: "drawers"
    function toggle(name: string): void { root.toggle(name); }
    function close(): void { root.close(); }
  }
}
