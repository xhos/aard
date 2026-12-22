import QtQuick
import qs

Rectangle {
  id: button
  property string glyph
  property bool filled: false
  property bool shown: true
  signal clicked

  implicitWidth: 34
  implicitHeight: 34
  radius: 17
  opacity: !shown ? 0 : enabled ? 1 : 0.35
  color: Qt.alpha(Theme.fg, (filled ? 0.16 : 0) + (mouse.containsMouse ? 0.1 : 0))
  scale: mouse.pressed ? 0.9 : 1
  Behavior on scale { NumberAnimation { duration: 120 } }
  Behavior on opacity { NumberAnimation { duration: 200 } }
  Behavior on color { ColorAnimation { duration: 160 } }

  Text {
    anchors.centerIn: parent
    text: button.glyph
    color: Theme.fg
    font.family: Theme.icons
    font.pixelSize: 20
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
