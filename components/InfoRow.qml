import QtQuick
import QtQuick.Layouts

RowLayout {
  id: row
  property string label
  property string value

  Label {
    Layout.fillWidth: true
    text: row.label
    small: true
    dim: true
  }
  Label {
    text: row.value
    small: true
  }
}
