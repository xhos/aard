import QtQuick
import qs

// DotMeter you can drag, click or scroll
Item {
  id: slider

  property real value: 0
  property bool dim: false
  property real peak: -1   // live level, 0-1, lights the volume dots it reaches; -1 for none
  property real cell: 8
  signal moved(real value)

  readonly property int count: Math.max(1, Math.floor(width / cell))
  readonly property int lit: Math.round(Math.min(1, Math.max(0, value)) * count)
  readonly property int reach: peak < 0 ? count : Math.round(Math.min(1, peak) * count)

  implicitHeight: 14

  function set(v: real): void {
    moved(Math.max(0, Math.min(1, v)));
  }

  Repeater {
    model: slider.count

    Rectangle {
      required property int index
      readonly property bool on: index < slider.lit
      x: index * slider.cell + (slider.cell - width) / 2
      y: (slider.height - height) / 2
      width: on ? 5 : 2.5
      height: width
      radius: width / 2
      color: !on ? Theme.dotOff : slider.dim ? Theme.muted : index < slider.reach ? Theme.fg : Qt.alpha(Theme.fg, 0.5)
      Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }
  }

  MouseArea {
    anchors.fill: parent
    anchors.topMargin: -6
    anchors.bottomMargin: -6
    preventStealing: true
    cursorShape: Qt.PointingHandCursor
    onPressed: m => slider.set(m.x / (slider.count * slider.cell))
    onPositionChanged: m => slider.set(m.x / (slider.count * slider.cell))
    onWheel: w => slider.set(slider.value + (w.angleDelta.y > 0 ? 0.02 : -0.02))
  }
}
