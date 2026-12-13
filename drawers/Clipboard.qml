import QtQuick
import Quickshell.Widgets
import qs
import qs.frame
import qs.services

Drawer {
  id: drawer

  readonly property int pad: 10
  readonly property int header: 44
  readonly property int maxList: 340
  readonly property var shown: {
    const terms = search.text.toLowerCase().split(/\s+/).filter(t => t);
    return terms.length ? Clip.entries.filter(e => terms.every(t => e.key.includes(t))) : Clip.entries;
  }

  function choose(i: int, paste: bool): void {
    const entry = shown[i];
    if (!entry) return;
    Drawers.close();
    paste ? Clip.paste(entry) : Clip.copy(entry);
  }

  name: "clipboard"
  bodyWidth: 620
  bodyHeight: header + Math.min(list.contentHeight, maxList) + pad
  maxHeight: header + maxList + pad
  Behavior on bodyHeight { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

  onOpenChanged: {
    if (!open) return;
    search.text = "";
    list.currentIndex = 0;
    list.positionViewAtBeginning();
    search.forceActiveFocus();
  }

  TextInput {
    id: search
    x: drawer.pad + 12
    width: parent.width - x - count.width - 2 * drawer.pad - 12
    height: drawer.header
    verticalAlignment: Text.AlignVCenter
    color: Theme.fg
    selectionColor: Theme.line
    font.family: Theme.ui
    font.pixelSize: 13
    cursorDelegate: Rectangle {
      width: 1
      color: Theme.fg
      visible: search.text !== ""
    }
    onTextChanged: list.currentIndex = 0

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: !search.text
      text: "clipboard"
      color: Theme.muted
      font: search.font
    }

    Keys.onPressed: e => {
      const ctrl = e.modifiers & Qt.ControlModifier;
      if (e.key === Qt.Key_Escape)
        Drawers.close();
      else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
        drawer.choose(list.currentIndex, !!(e.modifiers & Qt.ShiftModifier));
      else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || ctrl && (e.key === Qt.Key_J || e.key === Qt.Key_N))
        list.incrementCurrentIndex();
      else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || ctrl && (e.key === Qt.Key_K || e.key === Qt.Key_P))
        list.decrementCurrentIndex();
      else if (e.key === Qt.Key_Delete && e.modifiers & Qt.ShiftModifier)
        Clip.remove(drawer.shown[list.currentIndex]);
      else
        return;
      e.accepted = true;
    }
  }

  Text {
    id: count
    anchors.right: parent.right
    anchors.rightMargin: drawer.pad + 12
    height: drawer.header
    verticalAlignment: Text.AlignVCenter
    text: drawer.shown.length
    color: Theme.muted
    font.family: Theme.ui
    font.pixelSize: 12
  }

  ListView {
    id: list
    x: drawer.pad
    y: drawer.header
    width: parent.width - 2 * drawer.pad
    height: Math.min(contentHeight, drawer.maxList)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationWraps: true
    model: drawer.shown
    highlightMoveDuration: 90
    highlightMoveVelocity: -1
    highlightResizeDuration: 90
    highlightResizeVelocity: -1
    highlight: Rectangle {
      radius: 10
      color: Theme.line
    }

    delegate: Item {
      id: row
      required property var modelData
      required property int index
      readonly property bool current: ListView.isCurrentItem

      width: list.width
      height: modelData.image ? 64 : 34

      Row {
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Rectangle {
          visible: !!row.modelData.colour
          anchors.verticalCenter: parent.verticalCenter
          width: 10
          height: 10
          radius: 5
          color: row.modelData.colour || "transparent"
        }

        ClippingRectangle {
          visible: !!row.modelData.image
          width: visible ? Math.max(48, Math.min(120, 48 * row.modelData.ratio)) : 0
          height: 48
          radius: 8
          color: Theme.line

          Image {
            anchors.fill: parent
            source: row.modelData.image ?? ""
            sourceSize.height: 96
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }
        }

        Text {
          anchors.verticalCenter: parent.verticalCenter
          width: list.width - 24 - x - (size.visible ? size.width + 10 : 0)
          text: row.modelData.text
          elide: Text.ElideRight
          maximumLineCount: 1
          color: row.current ? Theme.fg : Qt.alpha(Theme.text, 0.72)
          font.family: Theme.ui
          font.pixelSize: 13
        }
      }

      Text {
        id: size
        visible: !!row.modelData.size
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: row.modelData.size ?? ""
        color: Theme.muted
        font.family: Theme.ui
        font.pixelSize: 12
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: list.currentIndex = row.index
        onClicked: m => m.button === Qt.MiddleButton ? Clip.remove(row.modelData) : drawer.choose(row.index, !!(m.modifiers & Qt.ShiftModifier))
      }
    }
  }
}
