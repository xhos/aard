import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

PanelWindow {
  id: win
  property string side: "left"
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
  implicitWidth: Theme.cardWidth
  implicitHeight: column.y + column.implicitHeight
  color: "transparent"
  WlrLayershell.namespace: "aard-widgets"
  WlrLayershell.layer: WlrLayer.Bottom

  ColumnLayout {
    id: column
    y: Sky.winter ? 14 : 0
    width: Theme.cardWidth
    spacing: Sky.winter ? 20 : Theme.gap
  }
}
