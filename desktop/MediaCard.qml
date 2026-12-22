import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs
import qs.components
import qs.services

Card {
  id: card
  readonly property var players: Mpris.players.values
  readonly property var player: players.find(p => p.isPlaying) ?? players.find(p => p.identity === "Spotify") ?? players[0] ?? null
  readonly property real length: player?.length ?? 0
  readonly property real position: Math.min(player?.position ?? 0, length)

  visible: player !== null
  spacing: 10

  backdrop: ArtGlow {
    anchors.fill: parent
    source: card.player?.trackArtUrl ?? ""
    running: (card.player?.isPlaying ?? false)
      && !Hypr.covered(Theme.barWidth + Theme.gap, Theme.edge + Theme.gap + card.parent.y + card.y, card.width, card.height)
  }

  function fmt(s) {
    s = Math.max(0, Math.floor(s));
    return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
  }

  Timer {
    interval: 1000
    repeat: true
    running: card.player?.isPlaying ?? false
    onTriggered: card.player.positionChanged()
  }

  RowLayout {
    spacing: 14

    ClippingRectangle {
      implicitWidth: 56
      implicitHeight: 56
      radius: 12
      color: Theme.line
      Image {
        anchors.fill: parent
        source: card.player?.trackArtUrl ?? ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(112, 112)
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4
      Label {
        Layout.fillWidth: true
        text: card.player?.trackTitle || "Nothing playing"
        color: Theme.fg
        font.pixelSize: 15
        font.weight: Font.DemiBold
      }
      Label {
        Layout.fillWidth: true
        text: card.player?.trackArtist ?? ""
        dim: true
      }
    }

    MediaButton {
      icon: Sky.dancing ? "M12 3v10.55c-.59-.34-1.27-.55-2-.55-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4V7h4V3z" : "M4.27 3L3 4.27l9 9v.28c-.59-.34-1.27-.55-2-.55-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4v-1.73L19.73 21 21 19.73z M14 7h4V3h-6v5.18l2 2z"
      shown: card.hovered
      onClicked: Sky.dance()
    }
  }

  SeekBar {
    Layout.fillWidth: true
    Layout.topMargin: 4
    value: card.length > 0 ? card.position / card.length : 0
    onSought: to => card.player.position = to * card.length
  }

  Item {
    Layout.fillWidth: true
    implicitHeight: controls.height

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: card.fmt(card.position)
      dim: true
      small: true
    }

    Row {
      id: controls
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 10

      MediaButton {
        icon: "M6 6h2v12H6z M18 6v12l-8.5-6z"
        enabled: card.player?.canGoPrevious ?? false
        onClicked: card.player.previous()
      }
      MediaButton {
        icon: card.player?.isPlaying ? "M7 5h3.5v14H7z M13.5 5H17v14h-3.5z" : "M8 5v14l11-7z"
        filled: true
        enabled: card.player?.canTogglePlaying ?? false
        onClicked: card.player.togglePlaying()
      }
      MediaButton {
        icon: "M16 6h2v12h-2z M6 6v12l8.5-6z"
        enabled: card.player?.canGoNext ?? false
        onClicked: card.player.next()
      }
    }

    Label {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: card.fmt(card.length)
      dim: true
      small: true
    }
  }
}
