import QtQuick
import qs

Column {
  id: dots
  property real value: 0
  property int count: 5
  property color color: Theme.text
  readonly property int lit: Math.round(Math.min(1, Math.max(0, value)) * count)

  spacing: 3
  anchors.horizontalCenter: parent?.horizontalCenter

  Repeater {
    model: dots.count
    Rectangle {
      required property int index
      readonly property bool on: dots.count - index <= dots.lit
      anchors.horizontalCenter: parent.horizontalCenter
      width: on ? 3.5 : 2
      height: width
      radius: width / 2
      color: on ? dots.color : Theme.dotOff
      Behavior on width { NumberAnimation { duration: 160 } }
    }
  }
}
