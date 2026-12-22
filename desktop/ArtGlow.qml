import QtQuick
import QtQuick.Effects

Item {
  id: glow
  property alias source: art.source
  property bool running: false
  property real angle: 0

  Timer {
    interval: 40
    repeat: true
    running: glow.running
    onTriggered: glow.angle += 0.2
  }

  Image {
    id: art
    width: 128
    height: 128
    sourceSize: Qt.size(64, 64)
    asynchronous: true
    retainWhileLoading: true
    visible: false
    onStatusChanged: if (status === Image.Ready) reveal.restart()
  }

  MultiEffect {
    id: blurred
    width: 128
    height: 128
    source: art
    blurEnabled: true
    blur: 1
    blurMax: 32
    saturation: 0.6
  }

  component Swirl: ShaderEffectSource {
    sourceItem: blurred
    sourceRect: Qt.rect(-32, -32, 192, 192)
    hideSource: true
    smooth: true
    width: glow.width * 2.4
    height: width
  }

  Item {
    id: swirls
    anchors.fill: parent

    Swirl {
      anchors.centerIn: parent
      rotation: glow.angle
    }

    Swirl {
      anchors.centerIn: parent
      anchors.horizontalCenterOffset: glow.width * 0.5
      anchors.verticalCenterOffset: -glow.height * 0.5
      scale: 0.6
      opacity: 0.6
      rotation: 140 - glow.angle * 1.6
    }

    NumberAnimation on opacity {
      id: reveal
      from: 0
      to: 1
      duration: 900
      easing.type: Easing.OutCubic
    }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.rgba(0, 0, 0, 0.5)
  }
}
