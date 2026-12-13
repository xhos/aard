import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

// the three sides of the frame the bar doesn't cover
Scope {
  id: root
  property var screen

  Variants {
    model: ["top", "right", "bottom"]

    PanelWindow {
      required property string modelData

      screen: root.screen
      anchors {
        top: modelData !== "bottom"
        bottom: modelData !== "top"
        left: modelData !== "right"
        right: true
      }
      implicitWidth: Theme.edge
      implicitHeight: Theme.edge
      exclusiveZone: Theme.edge
      color: Theme.frame
      mask: Region {}
      WlrLayershell.namespace: "aard-frame"
      WlrLayershell.layer: WlrLayer.Top
    }
  }
}
