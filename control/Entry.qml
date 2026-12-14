import QtQuick
import qs

// one line of a folded-out list; a lit dot marks the one in use
Item {
  id: entry

  property string text: ""
  property string detail: ""
  property bool active: false
  property bool busy: false
  property int level: -1   // signal, 1-4 dots
  property int glyph: 0
  signal clicked(var mouse)

  width: parent?.width ?? 0
  height: 34

  Rectangle {
    anchors.fill: parent
    radius: 10
    color: area.containsMouse ? Theme.line : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  Rectangle {
    x: 17 - width / 2
    anchors.verticalCenter: parent.verticalCenter
    width: entry.active || entry.busy ? 6 : 3
    height: width
    radius: width / 2
    color: entry.active || entry.busy ? Theme.fg : Theme.dotOff
    Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    SequentialAnimation on opacity {
      running: entry.busy
      loops: Animation.Infinite
      alwaysRunToEnd: true
      NumberAnimation { to: 0.2; duration: 450 }
      NumberAnimation { to: 1; duration: 450 }
    }
  }

  Text {
    x: 32
    width: parent.width - x - trail.width - 20
    anchors.verticalCenter: parent.verticalCenter
    text: entry.text
    elide: Text.ElideRight
    color: entry.active ? Theme.fg : Qt.alpha(Theme.text, 0.72)
    font.family: Theme.ui
    font.pixelSize: 13
  }

  Row {
    id: trail
    anchors.right: parent.right
    anchors.rightMargin: 12
    anchors.verticalCenter: parent.verticalCenter
    spacing: 8

    Text {
      visible: entry.detail !== ""
      width: Math.min(implicitWidth, entry.width * 0.5)
      anchors.verticalCenter: parent.verticalCenter
      text: entry.detail
      elide: Text.ElideRight
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 11
    }

    Text {
      visible: entry.glyph > 0
      anchors.verticalCenter: parent.verticalCenter
      text: entry.glyph > 0 ? String.fromCodePoint(entry.glyph) : ""
      color: Theme.muted
      font.family: Theme.icons
      font.pixelSize: 11
    }

    Row {
      visible: entry.level >= 0
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1

      Repeater {
        model: 4

        Item {
          required property int index
          readonly property bool on: index < entry.level
          width: 5
          height: 5

          Rectangle {
            anchors.centerIn: parent
            width: parent.on ? 4 : 2
            height: width
            radius: width / 2
            color: parent.on ? Theme.text : Theme.dotOff
          }
        }
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: m => entry.clicked(m)
  }
}
