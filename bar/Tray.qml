import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs
import qs.components

Column {
  spacing: 6
  bottomPadding: SystemTray.items.values.length > 0 ? 8 : 0
  width: Theme.barWidth

  Repeater {
    model: SystemTray.items

    Item {
      id: entry
      required property var modelData
      width: Theme.barWidth
      height: 18

      IconImage {
        anchors.centerIn: parent
        implicitSize: 14
        source: entry.modelData.icon
      }

      MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: m => {
          if (m.button === Qt.LeftButton && !entry.modelData.onlyMenu)
            entry.modelData.activate();
          else if (m.button === Qt.MiddleButton)
            entry.modelData.secondaryActivate();
          else if (entry.modelData.hasMenu)
            menu.open();
        }
        onWheel: w => entry.modelData.scroll(w.angleDelta.y, false)
      }

      QsMenuAnchor {
        id: menu
        menu: entry.modelData.menu
        anchor.item: entry
        anchor.rect.x: entry.width + 6
        anchor.rect.y: entry.height / 2
        anchor.gravity: Edges.Right
      }

      Tooltip {
        target: entry
        text: entry.modelData.tooltipTitle || entry.modelData.title
        shown: mouse.containsMouse && !menu.visible
      }
    }
  }
}
