import QtQuick
import qs

Item {
  id: meter
  property real value: 0
  property real cell: 8
  property color color: Theme.fg
  readonly property int count: Math.max(1, Math.floor(width / cell))
  readonly property int lit: Math.round(Math.min(1, Math.max(0, value)) * count)

  implicitHeight: cell

  Repeater {
    model: meter.count
    Rectangle {
      required property int index
      readonly property bool on: index < meter.lit
      x: index * meter.cell + (meter.cell - width) / 2
      y: (meter.cell - height) / 2
      width: on ? 5 : 2.5
      height: width
      radius: width / 2
      color: on ? meter.color : Theme.dotOff
      Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 220 } }
    }
  }
}
