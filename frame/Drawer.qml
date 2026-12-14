import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.components
import qs.services

// a body of frame that slides out of an edge, joined to it by fillets;
// always mapped so opening is just the slide
PanelWindow {
  id: win

  required property string name
  property string edge: "top"   // top | right | corner (top right)
  property real offset: -1      // from the start of the edge; -1 centres it
  property real length: 600     // along the edge
  property real depth: 300      // out of the edge
  property real maxLength: length
  property real maxDepth: depth
  default property alias content: body.data

  property bool open: Drawers.current === name
  property bool grab: open
  property real progress: open ? 1 : 0
  Behavior on progress { NumberAnimation { duration: 180; easing.type: Easing.OutQuart } }

  readonly property bool vertical: edge === "right"
  readonly property bool corner: edge === "corner"
  readonly property real out: depth * progress
  readonly property real fillet: Math.min(Theme.fillet, out)
  readonly property real start: offset < 0 ? (maxLength - length) / 2 + Theme.fillet : Theme.fillet

  anchors.top: !vertical || offset >= 0
  anchors.right: vertical || corner
  margins.top: vertical && offset >= 0 ? offset : 0
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: 0
  implicitWidth: corner ? maxDepth + Theme.fillet : vertical ? maxDepth : maxLength + 2 * Theme.fillet
  implicitHeight: corner ? maxLength + Theme.fillet : vertical ? maxLength + 2 * Theme.fillet : maxDepth
  color: "transparent"
  mask: Region { item: body }
  WlrLayershell.namespace: "aard-drawer"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: grab ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

  HyprlandFocusGrab {
    windows: [win]
    active: win.grab
    onCleared: if (win.grab) Drawers.close()
  }

  // joins the body to the edge before it (left or above)
  Fillet {
    corner: win.vertical ? "br" : "tr"
    size: win.fillet
    x: win.vertical ? win.width - size : body.x - size
    y: win.vertical ? body.y - size : 0
  }

  // and to the edge after it (right or below)
  Fillet {
    corner: win.vertical || win.corner ? "tr" : "tl"
    size: win.fillet
    x: win.vertical || win.corner ? win.width - size : body.x + body.width
    y: win.vertical || win.corner ? body.y + body.height : 0
  }

  Rectangle {
    id: body
    readonly property bool across: win.vertical || win.corner
    x: across ? win.width - win.out : win.start
    y: win.corner ? 0 : win.vertical ? win.start : win.out - height
    width: across ? win.depth : win.length
    height: across ? win.length : win.depth
    color: Theme.frame
    clip: true
    topLeftRadius: win.vertical ? Theme.radius : 0
    bottomLeftRadius: Theme.radius
    bottomRightRadius: across ? 0 : Theme.radius
  }
}
