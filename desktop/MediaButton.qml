import QtQuick
import qs

Rectangle {
  id: button
  property string glyph
  property bool filled: false
  signal clicked

  implicitWidth: 30
  implicitHeight: 30
  radius: 15
  opacity: enabled ? 1 : 0.35
  color: filled ? Theme.fg : mouse.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
  scale: mouse.pressed ? 0.9 : 1
  Behavior on scale { NumberAnimation { duration: 120 } }
  Behavior on color { ColorAnimation { duration: 160 } }

  Text {
    anchors.centerIn: parent
    text: button.glyph
    color: button.filled ? "#000000" : Theme.text
    font.pixelSize: 13
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
