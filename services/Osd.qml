pragma Singleton
import QtQuick
import Quickshell

// fed by notifications carrying x-canonical-private-synchronous, so the
// volume/brightness scripts need nothing aard-specific
Singleton {
  id: root

  property string kind: "volume"   // volume | brightness | mic
  property real value: 0
  property bool muted: false
  property bool shown: false

  function show(kind: string, value: real, muted: bool): void {
    root.kind = kind;
    root.value = Math.max(0, Math.min(1, value));
    root.muted = muted;
    shown = true;
    hide.restart();
  }

  Timer {
    id: hide
    interval: 1200
    onTriggered: root.shown = false
  }
}
