import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components

PanelWindow {
  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  mask: Region {}
  WlrLayershell.namespace: "aard-atmosphere"
  WlrLayershell.layer: WlrLayer.Background

  Drifting { anchors.fill: parent }
}
