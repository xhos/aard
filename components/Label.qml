import QtQuick
import qs

Text {
  property bool dim: false
  property bool small: false
  property bool caps: false

  color: dim ? Theme.muted : Theme.text
  font.family: Theme.mono
  font.pixelSize: small || caps ? Theme.small : Theme.body
  font.capitalization: caps ? Font.AllUppercase : Font.MixedCase
  topPadding: font.pixelSize * 0.2
  elide: Text.ElideRight
}
