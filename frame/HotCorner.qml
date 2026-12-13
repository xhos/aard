import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// the screen's top right corner: dwell there to open `target` by hover.
// only covers frame and gap, never window content
PanelWindow {
  id: win
  property string target: "notifications"

  anchors.top: true
  anchors.right: true
  exclusionMode: ExclusionMode.Ignore
  implicitWidth: 16
  implicitHeight: 16
  color: "transparent"
  WlrLayershell.namespace: "aard-hot"
  WlrLayershell.layer: WlrLayer.Top

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: Drawers.hot = containsMouse
  }

  Timer {
    running: area.containsMouse
    interval: 120
    onTriggered: Drawers.hoverOpen(win.target)
  }
}
