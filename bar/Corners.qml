import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

// concave fillets so the screen reads as a rounded inset inside the bar's frame
Scope {
  id: root
  property var screen

  Variants {
    model: ["tl", "tr", "bl", "br"]

    PanelWindow {
      id: corner
      required property string modelData
      readonly property bool top: modelData[0] === "t"
      readonly property bool left: modelData[1] === "l"

      screen: root.screen
      anchors {
        top: corner.top
        bottom: !corner.top
        left: corner.left
        right: !corner.left
      }
      exclusionMode: ExclusionMode.Normal
      exclusiveZone: 0
      implicitWidth: Hypr.frameRadius
      implicitHeight: Hypr.frameRadius
      color: "transparent"
      mask: Region {}
      WlrLayershell.namespace: "aard-corner"
      WlrLayershell.layer: WlrLayer.Top

      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          id: path
          readonly property real r: Hypr.frameRadius
          // the screen corner itself; the arc bows away from it
          readonly property real ox: corner.left ? 0 : r
          readonly property real oy: corner.top ? 0 : r

          fillColor: Theme.frame
          strokeWidth: -1
          startX: ox
          startY: oy

          PathLine { x: path.ox; y: path.r - path.oy }
          PathArc {
            x: path.r - path.ox
            y: path.oy
            radiusX: path.r
            radiusY: path.r
            direction: corner.left === corner.top ? PathArc.Clockwise : PathArc.Counterclockwise
          }
          PathLine { x: path.ox; y: path.oy }
        }
      }
    }
  }
}
