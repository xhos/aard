pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// one drawer out at a time; bind keys with `global, aard:<name>`
Singleton {
  id: root

  property string current: ""
  property bool hover: false   // opened by hover: no keyboard, closes when the pointer leaves
  property bool hot: false     // pointer in a hot corner

  // a key or click on a hover-opened drawer pins it instead of closing it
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

  // touching a hover-opened drawer keeps it, and gives it the keyboard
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
