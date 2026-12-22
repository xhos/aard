import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs
import qs.services

Item {
  id: card
  default property alias content: column.data
  property alias spacing: column.spacing
  property alias backdrop: backdrop.data
  property string title
  property string detail
  readonly property alias hovered: hover.hovered

  Layout.fillWidth: true
  implicitHeight: body.implicitHeight + body.anchors.margins * 2

  HoverHandler { id: hover }

  transform: Translate { id: thump }

  SequentialAnimation {
    id: knock
    NumberAnimation { target: thump; property: "y"; to: 5; duration: 70; easing.type: Easing.OutQuad }
    NumberAnimation { target: thump; property: "y"; to: 0; duration: 500; easing.type: Easing.OutElastic }
  }

  MouseArea {
    anchors.fill: parent
    enabled: Sky.winter
    onClicked: {
      knock.restart();
      cap.shed();
    }
  }

  ClippingRectangle {
    id: backdrop
    anchors.fill: parent
    color: Theme.card
    radius: Theme.radius
    contentUnderBorder: true
    border.width: 1
    border.color: Theme.cardBorder
  }

  ColumnLayout {
    id: body
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      margins: 18
    }
    spacing: 14

    RowLayout {
      visible: card.title !== ""
      spacing: 12
      Label {
        Layout.fillWidth: true
        text: card.title
        caps: true
        dim: true
      }
      Label {
        text: card.detail
        small: true
      }
    }

    ColumnLayout {
      id: column
      Layout.fillWidth: true
      Layout.maximumWidth: Infinity
      spacing: 12
    }
  }

  SnowCap { id: cap }
}
