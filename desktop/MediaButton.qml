import QtQuick
import QtQuick.Shapes
import qs

Rectangle {
  id: button
  property string icon
  property bool filled: false
  property bool shown: true
  signal clicked

  implicitWidth: 34
  implicitHeight: 34
  radius: 17
  visible: opacity > 0
  opacity: !shown ? 0 : enabled ? 1 : 0.35
  color: Qt.alpha(Theme.fg, (filled ? 0.16 : 0) + (mouse.containsMouse ? 0.1 : 0))
  scale: mouse.pressed ? 0.9 : 1
  Behavior on scale { NumberAnimation { duration: 120 } }
  Behavior on opacity { NumberAnimation { duration: 200 } }
  Behavior on color { ColorAnimation { duration: 160 } }

  Shape {
    anchors.centerIn: parent
    width: 24
    height: 24
    scale: 0.92
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeWidth: -1
      fillColor: Theme.fg
      PathSvg { path: button.icon }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
