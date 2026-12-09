import QtQuick
import qs

Text {
  property bool dim: false
  property bool caps: false

  color: dim ? Theme.muted : Theme.text
  font.family: Theme.mono
  font.pixelSize: caps ? 11 : 13
  font.capitalization: caps ? Font.AllUppercase : Font.MixedCase
  font.letterSpacing: caps ? 1.2 : 0
  elide: Text.ElideRight
}
