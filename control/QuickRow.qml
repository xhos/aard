import QtQuick
import qs
import qs.services

// a main-view row: the circle switches it, the rest opens its page; with a
// volume it gets a slider line under the title line
Item {
  id: row

  property int glyph
  property bool on: false
  property string title: ""
  property string detail: ""
  property real volume: -1
  signal toggled
  signal opened
  signal moved(real value)

  readonly property bool slider: volume >= 0

  width: parent?.width ?? 0
  height: slider ? 58 : 48

  Rectangle {
    anchors.fill: parent
    radius: Ui.radius
    color: area.containsMouse ? Theme.line : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: row.opened()
  }

  Circle {
    x: Ui.lead - width / 2
    anchors.verticalCenter: parent.verticalCenter
    glyph: row.glyph
    on: row.on
    onClicked: row.toggled()
  }

  // title line
  Item {
    x: Ui.body
    y: row.slider ? 9 : 0
    width: row.width - x - Ui.inset
    height: row.slider ? 20 : row.height

    Text {
      id: chevron
      anchors.right: parent.right
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: String.fromCodePoint(0xF0142)
      color: area.containsMouse ? Theme.fg : Theme.muted
      font.family: Theme.icons
      font.pixelSize: 14
    }

    Text {
      id: detail
      visible: text !== ""
      anchors.right: chevron.left
      anchors.rightMargin: 6
      width: Math.min(implicitWidth, parent.width * 0.5)
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: row.detail
      elide: Text.ElideRight
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 12
    }

    Text {
      width: (detail.visible ? detail.x : chevron.x) - 8
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: row.title
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.ui
      font.pixelSize: Ui.title
      font.weight: Font.Medium
    }
  }

  // slider line
  Item {
    visible: row.slider
    x: Ui.body
    y: 31
    width: row.width - x - Ui.inset
    height: 18

    DotSlider {
      width: parent.width - 34
      height: parent.height
      value: row.volume
      dim: !row.on
      onMoved: v => row.moved(v)
    }

    Text {
      anchors.right: parent.right
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: Math.round(row.volume * 100)
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 12
      font.features: Ui.tabular
    }
  }
}
