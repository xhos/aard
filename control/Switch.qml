import QtQuick
import qs

Rectangle {
  id: sw

  property bool on: false
  signal clicked

  width: 34
  height: 20
  radius: 10
  color: on ? Theme.fg : Theme.line
  Behavior on color { ColorAnimation { duration: 140 } }

  Rectangle {
    x: sw.on ? sw.width - width - 4 : 4
    anchors.verticalCenter: parent.verticalCenter
    width: 12
    height: 12
    radius: 6
    color: sw.on ? Theme.frame : Theme.muted
    Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
  }

  MouseArea {
    anchors.fill: parent
    anchors.margins: -6
    cursorShape: Qt.PointingHandCursor
    onClicked: sw.clicked()
  }
}
