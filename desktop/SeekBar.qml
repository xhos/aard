import QtQuick
import qs

Item {
  id: bar
  property real value: 0
  readonly property real shown: mouse.pressed ? mouse.at : value
  signal sought(real to)

  implicitHeight: 14

  Rectangle {
    id: track
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width
    height: mouse.containsMouse || mouse.pressed ? 7 : 4
    radius: height / 2
    color: Qt.alpha(Theme.fg, 0.18)
    Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Rectangle {
      width: Math.max(height, parent.width * bar.shown)
      height: parent.height
      radius: parent.radius
      color: Theme.fg
    }
  }

  MouseArea {
    id: mouse
    readonly property real at: Math.min(1, Math.max(0, mouseX / width))
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onReleased: bar.sought(at)
  }
}
