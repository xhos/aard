import QtQuick
import qs
import qs.services

// only there when iwd has a device
Tile {
  id: tile

  visible: Iwd.present
  on: Iwd.powered
  glyph: !Iwd.powered ? 0xF092E : Iwd.ssid ? 0xF0928 : 0xF092F
  title: Iwd.ssid || "wi-fi"
  detail: Iwd.error || (!Iwd.powered ? "off" : Iwd.pending ? `joining ${Iwd.pending}` : Iwd.ssid ? "connected" : "on")
  expandable: Iwd.powered
  onGlyphClicked: Iwd.setPowered(!Iwd.powered)
  onExpandedChanged: if (expanded) Iwd.scan()

  Repeater {
    model: tile.expanded ? Iwd.networks.slice(0, 12) : []

    Column {
      id: net
      required property var modelData
      readonly property bool asking: Iwd.askPassword === modelData.name
      width: parent.width

      Entry {
        text: net.modelData.name
        active: net.modelData.connected
        busy: Iwd.pending === net.modelData.name
        level: net.modelData.level
        glyph: net.modelData.type !== "open" && !net.modelData.known ? 0xF033E : 0
        onClicked: m => {
          if (m.button !== Qt.LeftButton) Iwd.forget(net.modelData);
          else if (net.modelData.connected) Iwd.disconnect();
          else Iwd.connect(net.modelData, "");
        }
      }

      Item {
        visible: net.asking
        width: parent.width
        height: visible ? 34 : 0

        TextInput {
          id: password
          x: 32
          width: parent.width - x - 12
          height: parent.height
          verticalAlignment: Text.AlignVCenter
          echoMode: TextInput.Password
          color: Theme.fg
          selectionColor: Theme.line
          font.family: Theme.ui
          font.pixelSize: 13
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

          onVisibleChanged: {
            text = "";
            if (visible) forceActiveFocus();
          }

          Keys.onPressed: e => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
              if (text) Iwd.connect(net.modelData, text);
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
