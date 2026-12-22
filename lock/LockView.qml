import QtQuick
import Quickshell.Services.Mpris
import qs
import qs.components
import qs.services

Item {
  id: view
  property bool main: true
  property real shown: 0
  readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? null

  focus: true
  Keys.onPressed: event => Locker.press(event)
  Component.onCompleted: {
    forceActiveFocus();
    shown = 1;
  }

  Behavior on shown { NumberAnimation { duration: 500; easing.type: Easing.InOutQuad } }

  Connections {
    target: Locker
    function onLeavingChanged() {
      if (Locker.leaving) view.shown = 0;
    }
    function onRejected() {
      shake.restart();
      cap.shed();
    }
  }

  Image {
    anchors.fill: parent
    source: Locker.wallpaper
    fillMode: Image.PreserveAspectCrop
    sourceSize: Qt.size(width, height)
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.rgba(0.02, 0.03, 0.06, 0.5 * view.shown)
  }

  Drifting {
    anchors.fill: parent
    amount: 0.62
  }

  SnowBank {
    anchors.bottom: parent.bottom
    width: parent.width
    height: 170
    opacity: view.shown
  }

  Column {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height * 0.3
    visible: view.main
    opacity: view.shown
    spacing: 12

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      Repeater {
        model: ["HH", ":", "mm"]
        Text {
          required property string modelData
          text: Qt.formatDateTime(Time.date, modelData)
          color: Theme.fg
          opacity: modelData === ":" && !Time.tick ? 0.25 : 1
          font.family: Theme.dot
          font.pixelSize: 220
          Behavior on opacity { NumberAnimation { duration: 300 } }
        }
      }
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: Qt.formatDateTime(Time.date, "dddd d MMMM")
      caps: true
      font.pixelSize: 16
      font.letterSpacing: 3
    }
  }

  Rectangle {
    id: field
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.horizontalCenterOffset: nudge
    y: parent.height * 0.62
    width: Theme.cardWidth
    height: 60
    radius: Theme.radius
    color: Theme.card
    border.width: 1
    border.color: shake.running ? Theme.urgent : Theme.cardBorder
    visible: view.main
    opacity: Locker.typed !== "" || Locker.checking || shake.running ? view.shown : 0
    property real nudge: 0
    Behavior on opacity { NumberAnimation { duration: 260 } }

    Row {
      anchors.centerIn: parent
      spacing: 6
      Repeater {
        model: Math.min(18, Locker.typed.length)
        Rectangle {
          width: 9
          height: 9
          radius: 4.5
          color: Theme.fg
          NumberAnimation on scale { from: 0; to: 1; duration: 160; easing.type: Easing.OutBack }
        }
      }
      SequentialAnimation on opacity {
        running: Locker.checking
        loops: Animation.Infinite
        alwaysRunToEnd: true
        NumberAnimation { to: 0.3; duration: 400 }
        NumberAnimation { to: 1; duration: 400 }
      }
    }

    SnowCap { id: cap }

    SequentialAnimation {
      id: shake
      loops: 3
      NumberAnimation { target: field; property: "nudge"; to: 9; duration: 45 }
      NumberAnimation { target: field; property: "nudge"; to: -9; duration: 90 }
      NumberAnimation { target: field; property: "nudge"; to: 0; duration: 45 }
      PauseAnimation { duration: 60 }
    }
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height * 0.74
    visible: view.main && view.player !== null
    opacity: view.shown
    text: `${view.player?.trackTitle}  ·  ${view.player?.trackArtist}`
    dim: true
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.BlankCursor
  }
}
