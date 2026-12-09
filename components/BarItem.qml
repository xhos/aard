import QtQuick
import qs

Text {
  id: item
  property bool dim: false
  property color tint: Theme.text
  property string tip: ""
  readonly property bool hovered: mouse.containsMouse
  signal clicked(var mouse)
  signal scrolled(int delta)

  width: Theme.barWidth
  height: 26
  horizontalAlignment: Text.AlignHCenter
  verticalAlignment: Text.AlignVCenter
  font.family: Theme.mono
  font.pixelSize: 11
  color: hovered ? Theme.fg : dim ? Theme.muted : tint
  Behavior on color { ColorAnimation { duration: 160 } }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: m => item.clicked(m)
    onWheel: w => item.scrolled(w.angleDelta.y)
  }

  Tooltip {
    target: item
    text: item.tip
    shown: item.hovered
  }
}
