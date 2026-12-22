import QtQuick
import qs
import qs.components
import qs.services

Card {
  spacing: 6

  Row {
    Repeater {
      model: ["HH", ":", "mm"]
      Text {
        required property string modelData
        text: Qt.formatDateTime(Time.date, modelData)
        color: Theme.fg
        opacity: modelData === ":" && !Time.tick ? 0.25 : 1
        font.family: Theme.dot
        font.pixelSize: Theme.display
        Behavior on opacity { NumberAnimation { duration: 300 } }
      }
    }
  }

  Label {
    text: Qt.formatDateTime(Time.date, "dddd d MMMM")
    caps: true
    dim: true
  }
}
