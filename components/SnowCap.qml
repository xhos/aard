import QtQuick
import QtQuick.Shapes
import qs
import qs.services

Shape {
  id: root
  visible: Season.winter
  property real radius: Theme.radius
  property real depth: 7
  property int seed: Math.floor(Math.random() * 10000)

  readonly property var outline: {
    const w = width, r = radius, pts = [];
    const from = Math.PI * 1.18;
    const arc = (cx, a0, a1, n) => {
      for (let i = 0; i <= n; i++) {
        const a = a0 + (a1 - a0) * i / n;
        pts.push({ x: cx + r * Math.cos(a), y: r + r * Math.sin(a), nx: Math.cos(a), ny: Math.sin(a) });
      }
    };
    arc(r, from, Math.PI * 1.5, 14);
    const n = Math.max(8, Math.round((w - 2 * r) / 4));
    for (let i = 1; i < n; i++)
      pts.push({ x: r + (w - 2 * r) * i / n, y: 0, nx: 0, ny: -1 });
    arc(w - r, Math.PI * 1.5, Math.PI * 3 - from, 14);
    return pts;
  }

  readonly property var drift: {
    const pts = outline;
    if (pts.length < 2 || width <= 0) return [];

    let s = seed * 9301 + 49297;
    const rand = () => (s = (s * 9301 + 49297) % 233280) / 233280;

    const p1 = rand() * 6.28, p2 = rand() * 6.28, p3 = rand() * 6.28;
    const lumps = [];
    for (let i = 0, k = 2 + Math.floor(rand() * 3); i < k; i++)
      lumps.push({ at: 0.15 + rand() * 0.7, w: 0.025 + rand() * 0.03, d: 3 + rand() * 4 });

    const last = pts.length - 1, top = [], under = [];
    pts.forEach((p, i) => {
      const u = i / last;
      const taper = Math.pow(Math.sin(Math.PI * u), 0.55);
      const heap = depth * (0.78 + 0.14 * Math.sin(u * 17 + p1) + 0.09 * Math.sin(u * 41 + p2)
        + 0.05 * Math.sin(u * 83 + p3));
      let hang = 1.4;
      for (const l of lumps) hang += l.d * Math.exp(-Math.pow((u - l.at) / l.w, 2));
      const up = heap * taper, down = hang * taper;
      top.push(Qt.point(p.x + p.nx * up, p.y + p.ny * up));
      under.push(Qt.point(p.x - p.nx * down, p.y - p.ny * down));
    });
    return top.concat(under.reverse(), [top[0]]);
  }

  preferredRendererType: Shape.CurveRenderer

  ShapePath {
    strokeWidth: -1
    fillGradient: LinearGradient {
      x1: 0; y1: -root.depth
      x2: 0; y2: root.depth
      GradientStop { position: 0; color: "#ffffff" }
      GradientStop { position: 0.55; color: "#f1f5fa" }
      GradientStop { position: 1; color: "#c9d6e4" }
    }
    PathPolyline { path: root.drift }
  }
}
