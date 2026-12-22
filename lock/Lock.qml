import QtQuick
import Quickshell.Wayland
import qs
import qs.services

WlSessionLock {
  locked: Locker.locked

  WlSessionLockSurface {
    id: surface
    color: "black"

    LockView {
      anchors.fill: parent
      main: surface.screen?.name === Theme.mainOutput
    }
  }
}
