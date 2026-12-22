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
      implicitWidth: 88
      implicitHeight: 88
      radius: 12
      color: Theme.line
      Image {
        anchors.fill: parent
        source: card.player?.trackArtUrl ?? ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(176, 176)
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: 3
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
      Item { Layout.fillHeight: true }
      RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: -6
        spacing: 2

        MediaButton {
          glyph: "󰒮"
          enabled: card.player?.canGoPrevious ?? false
          onClicked: card.player.previous()
        }
        MediaButton {
          glyph: card.player?.isPlaying ? "󰏤" : "󰐊"
          filled: true
          enabled: card.player?.canTogglePlaying ?? false
          onClicked: card.player.togglePlaying()
        }
        MediaButton {
          glyph: "󰒭"
          enabled: card.player?.canGoNext ?? false
          onClicked: card.player.next()
        }
        Item { Layout.fillWidth: true }
        MediaButton {
          glyph: Sky.dancing ? "󰎇" : "󰎊"
          shown: card.hovered
          onClicked: Sky.dance()
        }
      }
    }
  }

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 0

    SeekBar {
      Layout.fillWidth: true
      value: card.player && card.player.length > 0 ? card.player.position / card.player.length : 0
      onSought: to => card.player.position = to * card.player.length
    }

    RowLayout {
      Label {
        Layout.fillWidth: true
        text: card.fmt(card.player?.position ?? 0)
        dim: true
        small: true
      }
      Label {
        text: card.fmt(card.player?.length ?? 0)
        dim: true
        small: true
      }
    }
  }
}
