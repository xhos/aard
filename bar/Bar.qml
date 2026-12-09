import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
  id: bar

  anchors {
    left: true
    top: true
    bottom: true
  }
  implicitWidth: Theme.barWidth
  color: Theme.frame
  WlrLayershell.namespace: "aard-bar"
  WlrLayershell.layer: WlrLayer.Top

  Workspaces {
    anchors.top: parent.top
    anchors.topMargin: 12
  }

  Indicators {
    anchors.verticalCenter: parent.verticalCenter
  }

  Column {
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 12
    spacing: 0
    Tray {}
    Controls {}
    Item { width: 1; height: 8 }
    Clock {}
  }
}
