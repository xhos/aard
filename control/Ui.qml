pragma Singleton
import QtQuick
import Quickshell

// the control center's grid: every row puts its icon, text and trailing bits on these
Singleton {
  readonly property int lead: 24     // centre of the icon column
  readonly property int body: 48     // where text starts
  readonly property int inset: 12    // the right edge, and section labels' left
  readonly property int radius: 12

  readonly property int title: 13
  readonly property int small: 11
  readonly property var tabular: ({ "tnum": 1 })
}
