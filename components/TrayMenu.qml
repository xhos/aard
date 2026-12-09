import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs

PopupWindow {
  id: popup
  required property Item target
  property var menu: null
  property var stack: []
  readonly property var current: stack.length > 0 ? stack[stack.length - 1] : menu

  function show() {
    stack = [];
    visible = true;
  }

  function hide() {
    visible = false;
    stack = [];
  }

  anchor.item: target
  anchor.rect.x: target.width + 8
  anchor.rect.y: target.height / 2
  anchor.gravity: Edges.Right
  anchor.adjustment: PopupAdjustment.SlideY
  color: "transparent"
  implicitWidth: card.width
  implicitHeight: card.height

  HyprlandFocusGrab {
    windows: [popup]
    active: popup.visible
    onCleared: popup.hide()
  }

  QsMenuOpener {
    id: opener
    menu: popup.current
  }

  Rectangle {
    id: card
    width: Math.max(180, column.implicitWidth + 12)
    height: column.implicitHeight + 12
    radius: 12
    color: Qt.rgba(0.04, 0.04, 0.04, 0.94)
    border.width: 1
    border.color: "#1c1c1c"

    Column {
      id: column
      x: 6
      y: 6
      width: card.width - 12

      MenuRow {
        visible: popup.stack.length > 0
        label: "back"
        glyph: "‹"
        onActivated: popup.stack = popup.stack.slice(0, -1)
      }

      Repeater {
        model: opener.children

        Loader {
          id: slot
          required property var modelData
          width: column.width
          sourceComponent: modelData.isSeparator ? separator : row

          Component {
            id: separator
            Item {
              height: 9
              Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                width: column.width - 16
                height: 1
                color: "#1c1c1c"
              }
            }
          }

          Component {
            id: row
            MenuRow {
              entry: slot.modelData
              label: slot.modelData.text
              icon: slot.modelData.icon
              glyph: slot.modelData.hasChildren ? "›" : ""
              onActivated: {
                if (slot.modelData.hasChildren) {
                  popup.stack = popup.stack.concat([slot.modelData]);
                } else {
                  slot.modelData.triggered();
                  popup.hide();
                }
              }
            }
          }
        }
      }
    }
  }

  component MenuRow: Rectangle {
    id: r
    property var entry: null
    property string label
    property string icon: ""
    property string glyph: ""
    readonly property bool usable: entry ? entry.enabled : true
    readonly property bool checkable: entry ? entry.buttonType !== QsMenuButtonType.None : false
    readonly property bool checked: entry ? entry.checkState === Qt.Checked : false
    signal activated

    width: column.width
    implicitWidth: content.implicitWidth + 20
    height: 28
    radius: 8
    color: mouse.containsMouse && usable ? "#1c1c1c" : "transparent"
    opacity: usable ? 1 : 0.4

    Row {
      id: content
      anchors.verticalCenter: parent.verticalCenter
      x: 10
      spacing: 8

      Rectangle {
        visible: r.checkable
        anchors.verticalCenter: parent.verticalCenter
        width: 6
        height: 6
        radius: 3
        color: r.checked ? Theme.fg : "transparent"
        border.width: r.checked ? 0 : 1
        border.color: Theme.muted
      }

      IconImage {
        visible: r.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 14
        source: r.icon
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: r.label.replace(/_(?!_)/g, "").toLowerCase()
        color: Theme.text
        font.family: Theme.ui
        font.pixelSize: 13
      }
    }

    Text {
      visible: r.glyph !== "" && r.glyph !== "‹"
      anchors.right: parent.right
      anchors.rightMargin: 10
      anchors.verticalCenter: parent.verticalCenter
      text: r.glyph
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 15
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      enabled: r.usable
      cursorShape: Qt.PointingHandCursor
      onClicked: r.activated()
    }
  }
}
