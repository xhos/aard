import QtQuick
import QtQuick.Shapes
import qs
import qs.services

// a square of frame with a superellipse quarter cut from it, matching hyprland's
// rounding_power; `corner` is the solid one
Shape {
  id: root
  property string corner: "tl"
  property real size: 0
  property real power: Hypr.roundingPower

  readonly property var points: {
    const s = size, sx = corner[1] === "l" ? -1 : 1, sy = corner[0] === "t" ? -1 : 1;
    const cx = sx < 0 ? s : 0, cy = sy < 0 ? s : 0, e = 2 / power;
    const pts = [Qt.point(cx + sx * s, cy + sy * s)];
    for (let i = 0; i <= 32; i++) {
      const t = i / 32 * Math.PI / 2;
      pts.push(Qt.point(cx + sx * s * Math.pow(Math.cos(t), e), cy + sy * s * Math.pow(Math.sin(t), e)));
    }
    pts.push(pts[0]);
    return pts;
  }

  width: size
  height: size
  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    fillColor: Theme.frame
    strokeWidth: -1
    PathPolyline { path: root.points }
  }
}
