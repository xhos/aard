import QtQuick
import qs

// a page row on the grid: icon, title (and a subtitle or a slider line), and a
// trailing column for text and a radio or chevron; children go under it
Item {
  id: row

  property string title: ""
  property string subtitle: ""
  property string trailing: ""
  property int glyph: 0
  property string icon: ""
  property bool glyphAlert: false   // icon shown as muted
  property bool leadToggles: false  // the icon is its own button
  property string mark: ""          // radio, chevron, open
  property bool selected: false
  property bool active: false
  property bool busy: false
  property bool clickable: true
  property real volume: -1
  property bool muted: false
  property real level: -1           // live sound, 0-1
  default property alias extra: below.data
  signal clicked(var mouse)
  signal leadClicked
  signal moved(real value)

  readonly property bool slider: volume >= 0
  readonly property bool twoLines: slider || subtitle !== ""
  readonly property int head: slider ? 54 : twoLines ? 48 : 40

  width: parent?.width ?? 0
  height: head + below.implicitHeight

  Rectangle {
    width: parent.width
    height: row.head
    radius: Ui.radius
    color: row.clickable && area.containsMouse ? Theme.line : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }
  }

  MouseArea {
    id: area
    width: parent.width
    height: row.head
    enabled: row.clickable
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: m => row.clicked(m)
  }

  // icon column
  Item {
    visible: row.glyph > 0 || row.icon !== ""
    x: Ui.lead - width / 2
    y: (row.head - height) / 2
    width: 28
    height: 28

    Image {
      id: image
      visible: status === Image.Ready && !row.glyphAlert
      anchors.centerIn: parent
      width: 20
      height: 20
      source: row.icon
      sourceSize.width: 40
      sourceSize.height: 40
      asynchronous: true
    }

    Text {
      visible: !image.visible
      anchors.centerIn: parent
      text: row.glyph > 0 ? String.fromCodePoint(row.glyph) : ""
      color: row.glyphAlert ? Theme.urgent : lead.containsMouse || row.active ? Theme.fg : Theme.text
      font.family: Theme.icons
      font.pixelSize: 16
    }

    SequentialAnimation on opacity {
      running: row.busy
      loops: Animation.Infinite
      alwaysRunToEnd: true
      NumberAnimation { to: 0.25; duration: 450 }
      NumberAnimation { to: 1; duration: 450 }
    }

    MouseArea {
      id: lead
      anchors.fill: parent
      enabled: row.leadToggles
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: row.leadClicked()
    }
  }

  // title line
  Item {
    x: Ui.body
    y: row.twoLines ? 8 : 0
    width: row.width - x - Ui.inset
    height: row.twoLines ? 20 : row.head

    Item {
      id: mark
      visible: row.mark !== ""
      anchors.right: parent.right
      width: visible ? 14 : 0
      height: parent.height

      Rectangle {
        visible: row.mark === "radio"
        anchors.centerIn: parent
        width: row.selected ? 8 : 9
        height: width
        radius: width / 2
        color: row.selected ? Theme.fg : "transparent"
        border.width: row.selected ? 0 : 1.5
        border.color: area.containsMouse ? Theme.text : Theme.dotOff
      }

      Text {
        visible: row.mark === "chevron" || row.mark === "open"
        anchors.right: parent.right
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        text: String.fromCodePoint(row.mark === "open" ? 0xF0143 : 0xF0140)
        color: area.containsMouse ? Theme.fg : Theme.muted
        font.family: Theme.icons
        font.pixelSize: 14
      }
    }

    Text {
      id: trailing
      visible: text !== ""
      anchors.right: mark.left
      anchors.rightMargin: mark.visible ? 8 : 0
      width: Math.min(implicitWidth, parent.width * 0.45)
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      horizontalAlignment: Text.AlignRight
      text: row.trailing
      elide: Text.ElideRight
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 12
      font.features: Ui.tabular
    }

    Text {
      id: name
      width: Math.min(implicitWidth, (trailing.visible ? trailing.x : mark.x) - 12 - (row.level >= 0 ? 12 : 0))
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: row.title
      elide: Text.ElideRight
      color: row.active || area.containsMouse ? Theme.fg : Qt.alpha(Theme.text, 0.78)
      font.family: Theme.ui
      font.pixelSize: Ui.title
      font.weight: row.active ? Font.Medium : Font.Normal
    }

    // grows with whatever is playing
    Rectangle {
      visible: row.level >= 0
      x: name.width + 7 + (6 - width) / 2
      anchors.verticalCenter: parent.verticalCenter
      width: 2 + 4 * Math.max(0, row.level)
      height: width
      radius: width / 2
      color: Theme.fg
      opacity: row.level > 0.05 ? 1 : 0.25
    }
  }

  Text {
    visible: row.subtitle !== "" && !row.slider
    x: Ui.body
    y: 27
    width: row.width - x - Ui.inset
    text: row.subtitle
    elide: Text.ElideRight
    color: Theme.muted
    font.family: Theme.ui
    font.pixelSize: Ui.small
  }

  // slider line
  Item {
    visible: row.slider
    x: Ui.body
    y: 29
    width: row.width - x - Ui.inset
    height: 18

    DotSlider {
      width: parent.width - 34
      height: parent.height
      value: row.volume
      dim: row.muted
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

  Column {
    id: below
    y: row.head
    width: row.width
  }
}
