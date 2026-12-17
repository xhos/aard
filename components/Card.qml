import QtQuick
import QtQuick.Layouts
import qs

Rectangle {
  id: card
  default property alias content: column.data
  property int padding: 18
  property alias spacing: column.spacing

  Layout.fillWidth: true
  implicitHeight: column.implicitHeight + padding * 2
  color: Theme.card
  radius: Theme.radius
  border.width: 1
  border.color: Theme.cardBorder

  ColumnLayout {
    id: column
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      margins: card.padding
    }
    spacing: 10
  }

  SnowCap {
    width: card.width
    radius: card.radius
  }
}
