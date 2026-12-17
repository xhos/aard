import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

PanelWindow {
  id: win
  property string target: "control"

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
