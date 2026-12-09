import QtQuick
import Quickshell
import qs

PopupWindow {
  id: tip
  required property Item target
  property string text: ""
  property bool shown: false

  anchor.item: target
  anchor.rect.x: target.width + 8
  anchor.rect.y: target.height / 2
  anchor.gravity: Edges.Right
  anchor.adjustment: PopupAdjustment.All

  visible: delay.ready && text !== ""
  color: "transparent"
  implicitWidth: bg.implicitWidth
  implicitHeight: bg.implicitHeight

  Timer {
    id: delay
    property bool ready: false
    interval: 350
    running: tip.shown
    onTriggered: ready = true
  }

  Connections {
    target: tip
    function onShownChanged() {
      if (!tip.shown) delay.ready = false;
    }
  }

  Rectangle {
    id: bg
    implicitWidth: label.implicitWidth + 16
    implicitHeight: label.implicitHeight + 12
    radius: 8
    color: Qt.rgba(0.04, 0.04, 0.04, 0.94)
    border.width: 1
    border.color: "#1c1c1c"

    Text {
      id: label
      anchors.centerIn: parent
      text: tip.text
      color: Theme.text
      font.family: Theme.ui
      font.pixelSize: 12
    }
  }
}
