pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var limits: null
  readonly property var session: current(limits?.five_hour)
  readonly property var week: current(limits?.seven_day)

  function current(window): var {
    return window && window.resets_at * 1000 > Time.date.getTime() ? window : null;
  }

  FileView {
    path: `${Quickshell.env("HOME")}/.cache/aard-claude.json`
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: if (text()) root.limits = JSON.parse(text())
  }
}
