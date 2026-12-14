import QtQuick
import qs

// a round toggle: white when on
Rectangle {
  id: circle

  property int glyph
  property bool on: false
  signal clicked

  width: 32
  height: 32
  radius: 16
  color: on ? Theme.fg : area.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Theme.line
  Behavior on color { ColorAnimation { duration: 140 } }

  Text {
    anchors.centerIn: parent
    text: String.fromCodePoint(circle.glyph)
    color: circle.on ? Theme.frame : Theme.text
    font.family: Theme.icons
    font.pixelSize: 15
    Behavior on color { ColorAnimation { duration: 140 } }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: circle.clicked()
  }
}
