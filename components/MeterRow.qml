import QtQuick
import QtQuick.Layouts
import qs

RowLayout {
  id: row
  property string label
  property real value
  property bool scarce: false
  readonly property color tint: scarce && value >= 0.9 ? Theme.urgent : Theme.fg
  spacing: 12

  Label {
    Layout.preferredWidth: 40
    text: row.label
  }
  DotMeter {
    Layout.fillWidth: true
    value: row.value
    color: row.tint
  }
  Label {
    Layout.preferredWidth: 40
    horizontalAlignment: Text.AlignRight
    text: `${Math.round(row.value * 100)}%`
    color: row.tint
  }
}
