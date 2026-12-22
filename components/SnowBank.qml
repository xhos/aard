import QtQuick
import qs.services

ShaderEffect {
  property real depth: Sky.settled
  readonly property real seed: Math.random() * 1000
  readonly property real time: Sky.shimmer
  readonly property color light: Sky.light
  readonly property color shade: Sky.shade
  readonly property size size: Qt.size(width, height)

  visible: Sky.winter
  fragmentShader: Qt.resolvedUrl("../shaders/bank.frag.qsb")
}
