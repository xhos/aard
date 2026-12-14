import QtQuick
import Quickshell.Services.Pipewire
import qs

// one node in the mixer: icon (mutes), name, its live level over its volume,
// and a chooser that folds out under it
Item {
  id: row

  required property var node
  property string title: node?.description || node?.nickname || node?.name || ""
  property string subtitle: ""
  property string icon: ""
  property int glyph: 0xF057E
  property int mutedGlyph: 0xF075F
  property bool marked: false
  property bool open: false
  default property alias choices: chooser.data
  signal titleClicked

  readonly property var audio: node?.audio ?? null
  readonly property bool muted: audio?.muted ?? false

  width: parent?.width ?? 0
  height: 50 + (open ? chooser.implicitHeight : 0)

  PwNodePeakMonitor {
    id: meter
    node: row.node
    enabled: !row.muted
  }

  Item {
    x: 6
    y: 9
    width: 30
    height: 30

    Image {
      id: image
      visible: status === Image.Ready && !row.muted
      anchors.centerIn: parent
      width: 20
      height: 20
      source: row.icon
      sourceSize.width: 40
      sourceSize.height: 40
      asynchronous: true
      opacity: row.muted ? 0.3 : 1
    }

    Text {
      visible: !image.visible || row.muted
      anchors.centerIn: parent
      text: String.fromCodePoint(row.muted ? row.mutedGlyph : row.glyph)
      color: row.muted ? Theme.urgent : lead.containsMouse ? Theme.fg : Theme.text
      font.family: Theme.icons
      font.pixelSize: 15
    }

    MouseArea {
      id: lead
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: if (row.audio) row.audio.muted = !row.audio.muted
    }
  }

  Rectangle {
    visible: row.marked
    x: 40
    y: 15
    width: 5
    height: 5
    radius: 2.5
    color: Theme.fg
  }

  Item {
    id: head
    x: 50
    y: 8
    width: row.width - x - 44
    height: 16

    Text {
      id: name
      width: Math.min(implicitWidth, parent.width)
      text: row.title
      elide: Text.ElideRight
      color: names.containsMouse ? Theme.fg : row.marked ? Theme.fg : Qt.alpha(Theme.text, 0.82)
      font.family: Theme.ui
      font.pixelSize: 13
      font.weight: row.marked ? Font.Medium : Font.Normal
    }

    Text {
      x: name.width + 8
      width: parent.width - x
      anchors.baseline: name.baseline
      visible: width > 20
      text: row.subtitle
      elide: Text.ElideRight
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 11
    }

    MouseArea {
      id: names
      anchors.fill: parent
      anchors.margins: -4
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: row.titleClicked()
    }
  }

  Text {
    anchors.right: parent.right
    anchors.rightMargin: 12
    y: 8
    text: Math.round((row.audio?.volume ?? 0) * 100)
    color: Theme.muted
    font.family: Theme.ui
    font.pixelSize: 11
  }

  DotSlider {
    x: 50
    y: 29
    width: row.width - x - 12
    value: row.audio?.volume ?? 0
    dim: row.muted
    // in dB, so quiet sound still shows
    peak: meter.enabled && meter.peak > 0 ? Math.max(0, 1 + Math.log10(meter.peak) / 3) : 0
    onMoved: v => {
      if (!row.audio) return;
      row.audio.muted = false;
      row.audio.volume = v;
    }
  }

  Column {
    id: chooser
    x: 30
    y: 50
    width: row.width - 36
    visible: row.open
    bottomPadding: 4
  }
}
