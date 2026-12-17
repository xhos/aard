import QtQuick
import QtQuick.Particles
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

PanelWindow {
  id: win

  visible: Season.winter
  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  exclusionMode: ExclusionMode.Ignore
  color: "transparent"
  mask: Region {}
  WlrLayershell.namespace: "aard-snow"
  WlrLayershell.layer: WlrLayer.Background

  ParticleSystem {
    id: sys
    anchors.fill: parent
    running: win.visible
  }

  ImageParticle {
    system: sys
    groups: ["far"]
    source: "qrc:///particleresources/glowdot.png"
    color: "#d8e4f0"
    alpha: 0.45
    entryEffect: ImageParticle.Fade
  }

  ImageParticle {
    system: sys
    groups: ["near"]
    source: "qrc:///particleresources/glowdot.png"
    color: "#ffffff"
    alpha: 0.85
    rotationVariation: 180
    entryEffect: ImageParticle.Fade
  }

  Flakes {
    group: "far"
    rate: win.width / 260
    size: 7
    speed: 26
    sway: 14
  }

  Flakes {
    group: "near"
    rate: win.width / 640
    size: 13
    speed: 55
    sway: 26
  }

  property real wind: 0
  SequentialAnimation on wind {
    running: sys.running
    loops: Animation.Infinite
    NumberAnimation { to: 9; duration: 23000; easing.type: Easing.InOutSine }
    NumberAnimation { to: -5; duration: 31000; easing.type: Easing.InOutSine }
    NumberAnimation { to: 3; duration: 19000; easing.type: Easing.InOutSine }
    NumberAnimation { to: 0; duration: 17000; easing.type: Easing.InOutSine }
  }

  component Flakes: Item {
    id: f
    required property string group
    required property real rate
    required property real size
    required property real speed
    required property real sway
    property bool warm: false

    anchors.fill: parent
    readonly property int life: (win.height + 60) / (f.speed * 0.8) * 1000

    Emitter {
      system: sys
      group: f.group
      x: -win.width * 0.1
      y: -30
      width: win.width * 1.2
      height: 1
      emitRate: f.rate
      lifeSpan: f.life
      size: f.size
      sizeVariation: f.size * 0.45
      velocity: AngleDirection {
        angle: 90 + win.wind
        angleVariation: 12
        magnitude: f.speed
        magnitudeVariation: f.speed * 0.3
      }
    }

    Emitter {
      id: seed
      system: sys
      group: f.group
      width: win.width
      height: win.height
      enabled: false
      lifeSpan: f.life * 0.6
      lifeSpanVariation: f.life * 0.3
      size: f.size
      sizeVariation: f.size * 0.45
      velocity: AngleDirection {
        angle: 90 + win.wind
        angleVariation: 12
        magnitude: f.speed
        magnitudeVariation: f.speed * 0.3
      }
    }

    Wander {
      system: sys
      groups: [f.group]
      anchors.fill: parent
      xVariance: f.sway
      pace: f.sway * 2
      affectedParameter: Wander.Velocity
    }

    onHeightChanged: prewarm()
    Component.onCompleted: prewarm()

    function prewarm(): void {
      if (warm || !sys.running || height <= 0) return;
      warm = true;
      seed.burst(Math.round(f.rate * f.life / 1000 * 0.6));
    }
  }
}
