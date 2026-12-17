pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property bool winter: [11, 0, 1].includes(Time.date.getMonth())
}
