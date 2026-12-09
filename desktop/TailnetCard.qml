import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  spacing: 8

  Label {
    text: "Tailscale"
    caps: true
    dim: true
  }

  Text {
    text: Tailnet.state
    color: Tailnet.running ? Theme.fg : Theme.urgent
    font.family: Theme.mono
    font.pixelSize: 26
    font.weight: Font.DemiBold
  }

  RowLayout {
    Label {
      Layout.fillWidth: true
      text: Tailnet.self
    }
    Label {
      text: `${Tailnet.online}/${Tailnet.total} peers`
    }
  }

  Label {
    visible: Tailnet.ip !== ""
    text: Tailnet.ip
    dim: true
    font.pixelSize: 11
  }

  Rectangle {
    visible: Tailnet.servers.length > 0
    Layout.fillWidth: true
    Layout.topMargin: 4
    implicitHeight: 1
    color: Theme.line
  }

  GridLayout {
    visible: Tailnet.servers.length > 0
    Layout.fillWidth: true
    columns: 3
    columnSpacing: 12
    rowSpacing: 6

    Repeater {
      model: Tailnet.servers

      RowLayout {
        required property var modelData
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        spacing: 8

        Rectangle {
          implicitWidth: 6
          implicitHeight: 6
          radius: 3
          color: parent.modelData.online ? Theme.fg : "transparent"
          border.width: parent.modelData.online ? 0 : 1
          border.color: Theme.muted
        }

        Label {
          Layout.fillWidth: true
          text: parent.modelData.name
          dim: !parent.modelData.online
          font.pixelSize: 12
        }
      }
    }
  }
}
