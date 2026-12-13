import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.components
import qs.services

// a body of frame that slides out of the top edge, joined to it by fillets;
// always mapped so opening is just the slide
PanelWindow {
  id: win

  required property string name
  property real bodyWidth: 600
  property real bodyHeight: 300
  property real maxHeight: 600
  default property alias content: body.data

  readonly property bool open: Drawers.current === name
  property real progress: open ? 1 : 0
  Behavior on progress { NumberAnimation { duration: 180; easing.type: Easing.OutQuart } }

  readonly property real out: bodyHeight * progress
  readonly property real fillet: Math.min(Theme.fillet, out)

  anchors.top: true
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: 0
  implicitWidth: bodyWidth + 2 * Theme.fillet
  implicitHeight: maxHeight
  color: "transparent"
  mask: Region { item: body }
  WlrLayershell.namespace: "aard-drawer"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  HyprlandFocusGrab {
    windows: [win]
    active: win.open
    onCleared: if (win.open) Drawers.close()
  }

  Fillet {
    corner: "tr"
    size: win.fillet
    x: Theme.fillet - size
  }

  Fillet {
    corner: "tl"
    size: win.fillet
    x: Theme.fillet + win.bodyWidth
  }

  Rectangle {
    id: body
    x: Theme.fillet
    y: win.out - height
    width: win.bodyWidth
    height: win.bodyHeight
    color: Theme.frame
    bottomLeftRadius: Theme.radius
    bottomRightRadius: Theme.radius
  }
}
