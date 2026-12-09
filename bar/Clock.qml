import QtQuick
import qs
import qs.components
import qs.services

BarItem {
  property bool alt: false
  text: Qt.formatDateTime(Time.date, alt ? "dd\nMM" : "HH\nmm")
  font.family: Theme.dot
  font.pixelSize: 14
  lineHeight: 1.1
  height: implicitHeight
  tint: Theme.fg
  tip: Qt.formatDateTime(Time.date, "dddd, d MMMM yyyy")
  onClicked: alt = !alt
}
