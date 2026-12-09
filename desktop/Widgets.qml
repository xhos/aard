import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
  id: win
  property string side: "left"
  property int cardWidth: 280
  default property alias cards: column.data

  anchors {
    top: true
    left: side === "left"
    right: side === "right"
  }
  margins {
    top: Theme.gap
    left: Theme.gap
    right: Theme.gap
  }
  exclusionMode: ExclusionMode.Normal
  exclusiveZone: 0
  implicitWidth: cardWidth
  implicitHeight: column.implicitHeight
  color: "transparent"
  WlrLayershell.namespace: "aard-widgets"
  WlrLayershell.layer: WlrLayer.Bottom

  ColumnLayout {
    id: column
    width: win.cardWidth
    spacing: Theme.gap
  }
}
