import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs
import qs.control
import qs.frame
import qs.services

// the top right corner: live notification popups, or, toggled open, the controls
// over the whole notification history
Drawer {
  id: drawer

  readonly property bool history: Drawers.current === "control"
  readonly property int pad: 8

  // what's on screen; held while sliding out so the body doesn't collapse as it leaves
  property bool showingHistory: false
  property var model: []
  // a page of the controls takes the whole drawer
  readonly property bool paged: showingHistory && controls.page !== ""
  readonly property int header: showingHistory && !paged ? 44 : 0
  readonly property int above: showingHistory ? controls.height + header : 0

  function sync(): void {
    showingHistory = history;
    model = history ? Notifs.history : Notifs.popups;
    if (!history) controls.page = "";
  }

  function ago(n): string {
    const s = (Date.now() - (Notifs.times[n?.id] ?? Date.now())) / 1000;
    return s < 60 ? "now" : s < 3600 ? `${Math.floor(s / 60)}m` : s < 86400 ? `${Math.floor(s / 3600)}h` : `${Math.floor(s / 86400)}d`;
  }

  name: "control"
  edge: "corner"
  open: history || Notifs.popups.length > 0
  grab: history && !Drawers.hover
  depth: 380
  length: above + (paged ? 0 : list.height) + 2 * pad
  maxLength: Math.round((screen?.height ?? 1080) * 0.85)
  Behavior on length { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

  onHistoryChanged: {
    if (history) Notifs.seen();
    if (history || Notifs.popups.length > 0) sync();
  }
  onProgressChanged: if (progress === 0) sync()
  onGrabChanged: if (grab) keys.forceActiveFocus()

  Connections {
    target: Notifs
    function onPopupsChanged() {
      if (!drawer.history && (Notifs.popups.length > 0 || drawer.progress === 0)) drawer.sync();
    }
    function onHistoryChanged() {
      if (drawer.history) drawer.sync();
    }
  }

  Item {
    id: keys
    Keys.onEscapePressed: {
      if (controls.page !== "") controls.page = "";
      else Drawers.close();
    }
  }

  HoverHandler { id: inside }

  Timer {
    interval: 300
    running: drawer.history && Drawers.hover && !inside.hovered && !Drawers.hot
    onTriggered: Drawers.close()
  }

  Controls {
    id: controls
    visible: drawer.showingHistory
    x: drawer.pad
    y: drawer.pad
    width: parent.width - 2 * drawer.pad
  }

  Item {
    visible: drawer.showingHistory && !drawer.paged
    y: drawer.pad + controls.height
    width: parent.width
    height: drawer.header

    Rectangle {
      x: drawer.pad + 12
      width: parent.width - 2 * x
      height: 1
      color: Theme.line
    }

    Text {
      x: drawer.pad + 12
      height: parent.height
      verticalAlignment: Text.AlignVCenter
      text: Notifs.history.length ? "notifications" : "no notifications"
      color: Theme.muted
      font.family: Theme.ui
      font.pixelSize: 13
    }

    Row {
      anchors.right: parent.right
      anchors.rightMargin: drawer.pad + 12
      height: parent.height
      spacing: 16

      TextButton {
        anchors.verticalCenter: parent.verticalCenter
        text: "do not disturb"
        lit: Notifs.dnd
        onClicked: Notifs.dnd = !Notifs.dnd
      }

      TextButton {
        anchors.verticalCenter: parent.verticalCenter
        visible: Notifs.history.length > 0
        text: "clear"
        onClicked: Notifs.clear()
      }
    }
  }

  ListView {
    id: list
    x: drawer.pad
    y: drawer.above + drawer.pad
    visible: !drawer.paged
    width: parent.width - 2 * drawer.pad
    height: Math.max(0, Math.min(contentHeight, drawer.maxLength - drawer.above - 2 * drawer.pad))
    clip: true
    interactive: drawer.showingHistory
    boundsBehavior: Flickable.StopAtBounds
    model: drawer.model

    delegate: Item {
      id: card
      required property var modelData
      required property int index
      readonly property var n: modelData
      readonly property bool critical: n?.urgency === NotificationUrgency.Critical
      readonly property string icon: n?.image || Quickshell.iconPath(n?.appIcon || n?.desktopEntry || "", true)

      width: list.width
      height: body.implicitHeight + 28

      Timer {
        interval: card.n ? Notifs.timeout(card.n) : 0
        running: !drawer.showingHistory && interval > 0 && !hover.hovered
        onTriggered: Notifs.hide(card.n)
      }

      HoverHandler { id: hover }

      Rectangle {
        anchors.fill: parent
        radius: 14
        color: hover.hovered ? Theme.line : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
      }

      Rectangle {
        visible: card.index > 0 && !hover.hovered
        x: 12
        width: parent.width - 24
        height: 1
        color: Theme.line
      }

      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: m => m.button === Qt.MiddleButton ? Notifs.dismiss(card.n) : Notifs.activate(card.n)
      }

      ClippingRectangle {
        id: lead
        visible: card.icon !== ""
        x: 12
        y: 14
        width: visible ? (card.n?.image ? 36 : 20) : 0
        height: width
        radius: card.n?.image ? 10 : 0
        color: "transparent"

        Image {
          anchors.fill: parent
          source: card.icon
          sourceSize.width: 72
          sourceSize.height: 72
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }

      Column {
        id: body
        x: lead.visible ? lead.x + lead.width + 12 : 12
        y: 14
        width: card.width - x - 12
        spacing: 3

        Row {
          width: parent.width
          spacing: 6

          Rectangle {
            visible: card.critical
            anchors.verticalCenter: parent.verticalCenter
            width: 6
            height: 6
            radius: 3
            color: Theme.urgent
          }

          Text {
            width: parent.width - 40
            text: card.n?.appName ?? ""
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Theme.ui
            font.pixelSize: 11
          }
        }

        Text {
          width: parent.width - 28
          text: card.n?.summary ?? ""
          wrapMode: Text.Wrap
          maximumLineCount: 2
          elide: Text.ElideRight
          color: Theme.fg
          font.family: Theme.ui
          font.pixelSize: 13
          font.weight: Font.Medium
        }

        Text {
          visible: text !== ""
          width: parent.width
          text: card.n?.body ?? ""
          textFormat: Text.PlainText
          wrapMode: Text.Wrap
          maximumLineCount: drawer.showingHistory ? 6 : 3
          elide: Text.ElideRight
          color: Qt.alpha(Theme.text, 0.72)
          font.family: Theme.ui
          font.pixelSize: 12
          lineHeight: 1.1
        }

        Row {
          readonly property var actions: (card.n?.actions ?? []).filter(a => a.identifier !== "default" && a.text)
          visible: actions.length > 0
          topPadding: 6
          spacing: 16

          Repeater {
            model: parent.actions

            TextButton {
              required property var modelData
              text: modelData.text.toLowerCase()
              onClicked: modelData.invoke()
            }
          }
        }
      }

      Text {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 13
        text: hover.hovered ? String.fromCodePoint(0xF0156) : drawer.showingHistory ? drawer.ago(card.n) : ""
        color: close.containsMouse ? Theme.fg : Theme.muted
        font.family: hover.hovered ? Theme.icons : Theme.ui
        font.pixelSize: hover.hovered ? 13 : 11

        MouseArea {
          id: close
          anchors.fill: parent
          anchors.margins: -6
          enabled: hover.hovered
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: Notifs.dismiss(card.n)
        }
      }
    }
  }

  component TextButton: Text {
    id: button
    property bool lit: false
    signal clicked

    color: lit || area.containsMouse ? Theme.fg : Theme.muted
    font.family: Theme.ui
    font.pixelSize: 12

    MouseArea {
      id: area
      anchors.fill: parent
      anchors.margins: -4
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: button.clicked()
    }
  }
}
