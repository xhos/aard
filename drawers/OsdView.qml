import QtQuick
import qs
import qs.frame
import qs.services

// volume / brightness / mic level, out of the middle of the right edge
Drawer {
  id: drawer

  readonly property int count: 16
  readonly property int lit: Math.round(Osd.value * count)

  name: "osd"
  edge: "right"
  open: Osd.shown && Drawers.current !== "notifications"
  grab: false
  depth: 42
  length: 236

  Column {
    anchors.centerIn: parent
    spacing: 14

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: String.fromCodePoint(
        Osd.kind === "brightness" ? 0xF00DF
        : Osd.kind === "mic" ? (Osd.muted ? 0xF036D : 0xF036C)
        : Osd.muted ? 0xF075F : 0xF057E)
      color: Osd.muted ? Theme.urgent : Theme.fg
      font.family: Theme.icons
      font.pixelSize: 15
    }

    Column {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 4

      Repeater {
        model: drawer.count

        Item {
          required property int index
          readonly property bool on: !Osd.muted && drawer.count - index <= drawer.lit
          width: 8
          height: 8

          Rectangle {
            anchors.centerIn: parent
            width: parent.on ? 5 : 2.5
            height: width
            radius: width / 2
            color: parent.on ? Theme.fg : Theme.dotOff
            Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
          }
        }
      }
    }
  }
}
