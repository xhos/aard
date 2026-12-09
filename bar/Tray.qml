import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs
import qs.components

Item {
  id: root
  property int menusOpen: 0
  readonly property bool open: hover.hovered || menusOpen > 0
  readonly property int count: SystemTray.items.values.length

  visible: count > 0
  width: Theme.barWidth
  height: toggle.height + (open ? items.implicitHeight + 4 : 0)
  clip: true
  Behavior on height { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

  HoverHandler {
    id: hover
  }

  Column {
    id: items
    anchors.bottom: toggle.top
    anchors.bottomMargin: 4
    spacing: 6
    width: Theme.barWidth
    opacity: root.open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 180 } }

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
              menu.show();
          }
          onWheel: w => entry.modelData.scroll(w.angleDelta.y, false)
        }

        TrayMenu {
          id: menu
          target: entry
          menu: entry.modelData.menu
          onVisibleChanged: root.menusOpen += visible ? 1 : -1
        }

        Tooltip {
          target: entry
          text: entry.modelData.tooltipTitle || entry.modelData.title
          shown: mouse.containsMouse && !menu.visible
        }
      }
    }
  }

  BarIcon {
    id: toggle
    anchors.bottom: parent.bottom
    glyph: 0xF0143
    dim: !root.open
    rotation: root.open ? 180 : 0
    tip: root.open ? "" : `${root.count} in tray`
    Behavior on rotation { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
  }
}
