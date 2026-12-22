pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var events: []
  property bool stale: true

  Timer {
    interval: root.stale ? 60000 : 900000
    running: addresses.loaded
    repeat: true
    triggeredOnStart: true
    onTriggered: sync.running = true
  }

  FileView {
    id: addresses
    path: `${Quickshell.env("HOME")}/.config/aard/calendars`
    watchChanges: true
    printErrors: false
    onFileChanged: {
      reload();
      sync.running = true;
    }
  }

  Process {
    id: sync
    command: ["aard-calendar", addresses.path]
    stdout: StdioCollector { id: output }
    onExited: code => {
      root.stale = code !== 0;
      if (!root.stale) root.events = JSON.parse(output.text);
    }
  }
}
