import QtQuick
import qs
import qs.services

// a round glyph that switches the thing, its title over a detail (or `middle`),
// and a list that folds out underneath
Item {
  id: tile

  property int glyph
  property bool on: false
  property bool expanded: false
  property bool expandable: true
  property string title: ""
  property string detail: ""
  property alias middle: mid.data
  property int maxFold: 420   // past this the fold-out scrolls
  default property alias content: list.data
  signal glyphClicked
  signal expand

  readonly property int head: 48

  width: parent?.width ?? 0
  height: head + (expanded ? fold.height : 0)

  Rectangle {
    anchors.fill: parent
    radius: 16
    color: Theme.line
    opacity: tile.expanded ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 160 } }
  }

  MouseArea {
    id: headArea
    width: parent.width
    height: tile.head
    enabled: tile.expandable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      Drawers.pin();
      tile.expand();
    }
  }

  Rectangle {
    x: 9
    y: 9
    width: 30
    height: 30
    radius: 15
    color: tile.on ? Theme.fg : button.containsMouse ? Qt.rgba(1, 1, 1, 0.16) : Theme.line
    Behavior on color { ColorAnimation { duration: 140 } }

    Text {
      anchors.centerIn: parent
      text: String.fromCodePoint(tile.glyph)
      color: tile.on ? Theme.frame : Theme.text
      font.family: Theme.icons
      font.pixelSize: 15
      Behavior on color { ColorAnimation { duration: 140 } }
    }

    MouseArea {
      id: button
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: tile.glyphClicked()
    }
  }

  Column {
    x: 52
    y: (tile.head - height) / 2
    width: parent.width - x - (tile.expandable ? 36 : 14)
    spacing: 3

    Text {
      width: parent.width
      text: tile.title
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.ui
      font.pixelSize: 13
      font.weight: Font.Medium
    }

    Text {
      visible: mid.children.length === 0
      width: parent.width
      text: tile.detail
      elide: Text.ElideRight
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 11
    }

    Item {
      id: mid
      visible: children.length > 0
      width: parent.width
      height: childrenRect.height
    }
  }

  Text {
    visible: tile.expandable
    x: parent.width - 32
    width: 20
    height: tile.head
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    text: String.fromCodePoint(tile.expanded ? 0xF0143 : 0xF0140)
    color: headArea.containsMouse ? Theme.fg : Theme.muted
    font.family: Theme.icons
    font.pixelSize: 14
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  Flickable {
    id: fold
    x: 6
    y: tile.head
    width: parent.width - 12
    height: Math.min(list.implicitHeight, tile.maxFold)
    visible: tile.expanded
    clip: true
    contentHeight: list.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: list
      width: fold.width
      bottomPadding: 6
    }
  }
}
