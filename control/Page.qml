import QtQuick
import qs

// a detail page: back and title, an optional switch, and a body that scrolls past maxBody
Column {
  id: page

  property string title: ""
  property bool switchable: false
  property bool switchOn: false
  property int maxBody: 600
  default property alias content: list.data
  signal back
  signal switched

  Item {
    width: page.width
    height: 44

    MouseArea {
      id: backArea
      width: Ui.body + heading.implicitWidth + 12
      height: parent.height
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: page.back()
    }

    Text {
      x: Ui.lead - width / 2
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: String.fromCodePoint(0xF0141)
      color: backArea.containsMouse ? Theme.fg : Theme.muted
      font.family: Theme.icons
      font.pixelSize: 16
    }

    Text {
      id: heading
      x: Ui.body
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: page.title
      color: Theme.fg
      font.family: Theme.ui
      font.pixelSize: 14
      font.weight: Font.Medium
    }

    Switch {
      visible: page.switchable
      anchors.right: parent.right
      anchors.rightMargin: Ui.inset
      anchors.verticalCenter: parent.verticalCenter
      on: page.switchOn
      onClicked: page.switched()
    }
  }

  Flickable {
    width: page.width
    height: Math.min(list.implicitHeight, page.maxBody)
    clip: true
    contentHeight: list.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: list
      width: page.width
      bottomPadding: 4
    }
  }
}
