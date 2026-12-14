import QtQuick
import qs

// a section label
Text {
  width: parent?.width ?? 0
  height: 30
  leftPadding: Ui.inset
  bottomPadding: 6
  verticalAlignment: Text.AlignBottom
  color: Theme.muted
  font.family: Theme.ui
  font.pixelSize: 10
  font.weight: Font.Medium
  font.capitalization: Font.AllUppercase
  font.letterSpacing: 1
}
