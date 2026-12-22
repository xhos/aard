import QtQuick
import qs.services

Item {
  id: root
  property real amount: 0.5

  component Layer: ShaderEffect {
    readonly property real time: Sky.time
    readonly property real beat: Sky.beat
    readonly property real amount: root.amount
    readonly property color light: Sky.light
    readonly property size size: Qt.size(width, height)
    anchors.fill: parent
  }

  Layer {
    visible: Sky.winter
    fragmentShader: Qt.resolvedUrl("../shaders/snowfield.frag.qsb")
  }

  Layer {
    readonly property real autumn: Sky.season === "autumn" ? 1 : 0
    visible: Sky.season === "spring" || Sky.season === "autumn"
    fragmentShader: Qt.resolvedUrl("../shaders/flora.frag.qsb")
  }

  Layer {
    readonly property real night: 1 - Sky.day
    visible: Sky.season === "summer"
    fragmentShader: Qt.resolvedUrl("../shaders/meadow.frag.qsb")
  }
}
