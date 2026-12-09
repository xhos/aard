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

  Column {
    anchors.top: parent.top
    anchors.topMargin: 10
    spacing: 12
    Logo {}
    Workspaces {}
  }

  Indicators {
    anchors.verticalCenter: parent.verticalCenter
  }

  Column {
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 10
    spacing: 10
    Tray {}
    Controls {}
    Clock {}
  }
}
