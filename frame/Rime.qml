import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

PanelWindow {
  visible: Sky.winter
  anchors {
    bottom: true
    left: true
    right: true
  }
  implicitHeight: 64
  exclusiveZone: 0
  color: "transparent"
  mask: Region {}
  WlrLayershell.namespace: "aard-rime"
  WlrLayershell.layer: WlrLayer.Bottom

  SnowBank { anchors.fill: parent }
}
