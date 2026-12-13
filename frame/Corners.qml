import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import qs.services

// rounds the inside of the frame, concentric with window corners
Scope {
  id: root
  property var screen

  Variants {
    model: ["tl", "tr", "bl", "br"]

    PanelWindow {
      id: win
      required property string modelData

      screen: root.screen
      anchors {
        top: modelData[0] === "t"
        bottom: modelData[0] === "b"
        left: modelData[1] === "l"
        right: modelData[1] === "r"
      }
      exclusionMode: ExclusionMode.Normal
      exclusiveZone: 0
      implicitWidth: Hypr.frameRadius
      implicitHeight: Hypr.frameRadius
      color: "transparent"
      mask: Region {}
      WlrLayershell.namespace: "aard-frame"
      WlrLayershell.layer: WlrLayer.Top

      Fillet {
        corner: win.modelData
        size: Hypr.frameRadius
      }
    }
  }
}
