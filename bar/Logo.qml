import QtQuick
import qs
import qs.components

BarIcon {
  glyph: 0xF313
  tint: Theme.fg
  font.pixelSize: 16
  tip: "launcher"
  onClicked: Config.run("vicinae toggle")
}
