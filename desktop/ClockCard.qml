import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  padding: 20
  spacing: 4

  Row {
    Layout.alignment: Qt.AlignHCenter
    Text {
      text: Qt.formatDateTime(Time.date, "HH")
      color: Theme.fg
      font.family: Theme.dot
      font.pixelSize: 64
    }
    Text {
      text: ":"
      color: Theme.fg
      opacity: Time.tick ? 1 : 0.25
      font.family: Theme.dot
      font.pixelSize: 64
      Behavior on opacity { NumberAnimation { duration: 300 } }
    }
    Text {
      text: Qt.formatDateTime(Time.date, "mm")
      color: Theme.fg
      font.family: Theme.dot
      font.pixelSize: 64
    }
  }

  Label {
    Layout.alignment: Qt.AlignHCenter
    text: Qt.formatDateTime(Time.date, "dddd")
    dim: true
    font.pixelSize: 12
  }

  Label {
    Layout.alignment: Qt.AlignHCenter
    text: Qt.formatDateTime(Time.date, "d MMMM")
    font.pixelSize: 12
  }
}
