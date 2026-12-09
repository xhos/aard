import QtQuick
import Quickshell.Hyprland
import qs

Column {
  id: root
  readonly property var list: Hyprland.workspaces.values
    .filter(w => w.id > 0)
    .sort((a, b) => a.id - b.id)

  width: Theme.barWidth

  Repeater {
    model: root.list

    Item {
      id: ws
      required property var modelData
      required property int index
      readonly property bool newGroup: index > 0 && root.list[index - 1].monitor !== modelData.monitor
      readonly property bool occupied: modelData.toplevels.values.length > 0
      readonly property bool focusedMonitor: modelData.monitor === Hyprland.focusedMonitor

      width: Theme.barWidth
      height: dot.height + 7 + (newGroup ? 12 : 0)

      Rectangle {
        id: dot
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: 6
        height: ws.modelData.active ? 22 : 6
        radius: 3
        color: ws.modelData.urgent ? Theme.urgent
          : ws.modelData.active ? (ws.focusedMonitor ? Theme.fg : Qt.alpha(Theme.fg, 0.4))
          : mouse.containsMouse ? Theme.fg
          : ws.occupied ? Qt.alpha(Theme.fg, 0.55)
          : Qt.alpha(Theme.fg, 0.25)
        Behavior on height { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 160 } }
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: ws.modelData.activate()
      }
    }
  }
}
