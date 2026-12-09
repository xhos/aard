import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs
import qs.components

Card {
  id: card
  readonly property var players: Mpris.players.values
  readonly property var player: players.find(p => p.isPlaying) ?? players.find(p => p.identity === "Spotify") ?? players[0] ?? null

  visible: player !== null
  spacing: 12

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
    spacing: 12

    ClippingRectangle {
      implicitWidth: 46
      implicitHeight: 46
      radius: 10
      color: Qt.rgba(1, 1, 1, 0.06)
      Image {
        anchors.fill: parent
        source: card.player?.trackArtUrl ?? ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(92, 92)
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 2
      Label {
        Layout.fillWidth: true
        text: card.player?.identity ?? ""
        caps: true
        dim: true
        font.pixelSize: 10
      }
      Label {
        Layout.fillWidth: true
        text: card.player?.trackTitle || "Nothing playing"
        color: Theme.fg
        font.weight: Font.DemiBold
      }
      Label {
        Layout.fillWidth: true
        text: card.player?.trackArtist ?? ""
        dim: true
        font.pixelSize: 12
      }
    }
  }

  DotMeter {
    Layout.fillWidth: true
    cell: 7
    value: card.player && card.player.length > 0 ? card.player.position / card.player.length : 0
  }

  RowLayout {
    Label {
      Layout.fillWidth: true
      text: card.player ? `${card.fmt(card.player.position)} / ${card.fmt(card.player.length)}` : ""
      dim: true
      font.pixelSize: 11
    }

    MediaButton {
      glyph: "⏮"
      enabled: card.player?.canGoPrevious ?? false
      onClicked: card.player.previous()
    }

    MediaButton {
      glyph: card.player?.isPlaying ? "⏸" : "⏵"
      filled: true
      enabled: card.player?.canTogglePlaying ?? false
      onClicked: card.player.togglePlaying()
    }

    MediaButton {
      glyph: "⏭"
      enabled: card.player?.canGoNext ?? false
      onClicked: card.player.next()
    }
  }
}
