pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property string mainOutput: "HDMI-A-2"

  readonly property color ink: "#212121"
  readonly property color text: "#eeffff"
  readonly property color fg: "#ffffff"
  readonly property color muted: "#888f8f"
  readonly property color urgent: "#f07178"
  readonly property color sage: "#c3e88d"
  readonly property color amber: "#ffcb6b"

  readonly property color card: Qt.rgba(0.035, 0.035, 0.035, 0.84)
  readonly property color cardBorder: Qt.rgba(1, 1, 1, 0.06)
  readonly property color line: Qt.rgba(1, 1, 1, 0.09)
  readonly property color dotOff: Qt.rgba(1, 1, 1, 0.28)

  readonly property string mono: "MonoSpec"
  readonly property string ui: "Inter Variable"
  readonly property string dot: "Ndot 57"
  readonly property string dotCaps: "Ndot55Caps"
  readonly property string icons: "Hack Nerd Font Mono"

  readonly property int barWidth: 30
  readonly property int edge: 8
  readonly property int fillet: 14
  readonly property color frame: "#0a0a0a"
  readonly property int gap: 10
  readonly property int radius: 22
}
