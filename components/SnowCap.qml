import QtQuick
import qs
import qs.services

ShaderEffect {
  id: cap

  readonly property real lift: 14
  readonly property real radius: Theme.radius
  readonly property real seed: Math.random() * 1000
  readonly property real time: Sky.shimmer
  readonly property color light: Sky.light
  readonly property color shade: Sky.shade
  readonly property size size: Qt.size(width, height)
  property real depth: 0.4 + Math.random() * 0.2
  property real hole: 0
  property real holeX: 0

  y: -lift
  width: parent.width
  height: lift + radius + 20
  visible: Sky.winter
  fragmentShader: Qt.resolvedUrl("../shaders/pile.frag.qsb")

  function shed(): void {
    powder.burst(12, width - 12, depth);
    fall.restart();
  }

  function slip(): void {
    holeX = width * (0.2 + 0.6 * Math.random());
    powder.burst(holeX - 34, holeX + 34, 0.5);
    slide.restart();
  }

  NumberAnimation { id: fall; target: cap; property: "depth"; to: 0; duration: 380; easing.type: Easing.OutQuad }
  NumberAnimation { id: slide; target: cap; property: "hole"; to: 1; duration: 450; easing.type: Easing.InQuad }

  Timer {
    interval: 5000
    repeat: true
    running: Sky.winter
    onTriggered: {
      const pace = cap.depth < 0.3 ? 0.025 : 0.003;
      cap.depth = Math.min(1, Math.max(0, cap.depth + pace));
      cap.hole = Math.max(0, cap.hole - 0.01);
      if (Sky.open && cap.depth === 1 && cap.hole === 0 && Math.random() < 0.007) cap.slip();
    }
  }

  ShaderEffect {
    id: powder
    readonly property real lift: cap.lift
    readonly property color light: Sky.light
    readonly property size size: Qt.size(width, height)
    property real time: 0
    property real from: 0
    property real to: 0
    property real mass: 0
    property real seed: 0

    width: parent.width
    height: Math.min(240, cap.parent.height + lift)
    visible: flight.running
    fragmentShader: Qt.resolvedUrl("../shaders/burst.frag.qsb")

    function burst(left, right, weight): void {
      from = left;
      to = right;
      mass = weight;
      seed = Math.random() * 1000;
      flight.restart();
    }

    NumberAnimation on time {
      id: flight
      running: false
      from: 0
      to: 2
      duration: 2000
    }
  }
}
