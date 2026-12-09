pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property date date: clock.date
  readonly property bool tick: clock.seconds % 2 === 0

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }
}
