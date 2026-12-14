import QtQuick
import qs
import qs.services

Page {
  id: page

  function glyph(net): int {
    const locked = net.type !== "open" && !net.known;
    return [locked ? 0xF0921 : 0xF091F, locked ? 0xF0924 : 0xF0922,
            locked ? 0xF0927 : 0xF0925, locked ? 0xF092A : 0xF0928][Math.max(0, net.level - 1)];
  }

  title: "wi-fi"
  switchable: true
  switchOn: Iwd.powered
  onSwitched: Iwd.setPowered(!Iwd.powered)
  onVisibleChanged: if (visible) Iwd.scan()

  ListRow {
    visible: !Iwd.powered
    clickable: false
    title: "wi-fi is off"
  }

  Text {
    visible: Iwd.error !== ""
    x: Ui.body
    width: parent.width - x - Ui.inset
    height: 28
    verticalAlignment: Text.AlignVCenter
    text: Iwd.error
    elide: Text.ElideRight
    color: Theme.urgent
    font.family: Theme.ui
    font.pixelSize: Ui.small
  }

  Caps {
    visible: Iwd.powered
    text: "networks"
  }

  Repeater {
    model: page.visible && Iwd.powered ? Iwd.networks.slice(0, 14) : []

    ListRow {
      id: row
      required property var modelData
      readonly property var net: modelData
      readonly property bool asking: Iwd.askPassword === net.name

      title: net.name
      subtitle: Iwd.pending === net.name ? "connecting…" : net.connected ? "connected" : net.known ? "saved" : ""
      glyph: page.glyph(net)
      active: net.connected
      busy: Iwd.pending === net.name
      onClicked: m => {
        if (m.button !== Qt.LeftButton) Iwd.forget(net);
        else if (net.connected) Iwd.disconnect();
        else Iwd.connect(net, "");
      }

      Item {
        visible: row.asking
        width: row.width
        height: visible ? 40 : 0

        TextInput {
          id: password
          x: Ui.body
          width: parent.width - x - Ui.inset
          height: 32
          verticalAlignment: Text.AlignVCenter
          echoMode: TextInput.Password
          color: Theme.fg
          selectionColor: Theme.line
          font.family: Theme.ui
          font.pixelSize: Ui.title
          cursorDelegate: Rectangle {
            width: 1
            color: Theme.fg
          }

          Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !password.text
            text: "password"
            color: Theme.muted
            font: password.font
          }

          Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: password.activeFocus ? Theme.muted : Theme.line
          }

          onVisibleChanged: {
            text = "";
            if (visible) forceActiveFocus();
          }

          Keys.onPressed: e => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
              if (text) Iwd.connect(row.net, text);
            } else if (e.key === Qt.Key_Escape) {
              Iwd.askPassword = "";
            } else {
              return;
            }
            e.accepted = true;
          }
        }
      }
    }
  }
}
