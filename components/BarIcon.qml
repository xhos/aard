import QtQuick
import qs

BarItem {
  property int glyph
  text: String.fromCodePoint(glyph)
  font.family: Theme.icons
  font.pixelSize: 15
  topPadding: 5
  bottomPadding: 5
}
