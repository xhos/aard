pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pam

Singleton {
  id: root

  readonly property alias locked: state.locked
  readonly property bool checking: pam.active
  property string typed: ""
  property bool leaving: false
  property string wallpaper: ""
  signal rejected

  function lock(): void {
    typed = "";
    leaving = false;
    state.locked = true;
  }

  function press(event): void {
    event.accepted = true;
    if (checking || leaving) return;
    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
      if (typed !== "") pam.start();
    } else if (event.key === Qt.Key_Escape || event.key === Qt.Key_Backspace && event.modifiers & Qt.ControlModifier) {
      typed = "";
    } else if (event.key === Qt.Key_Backspace) {
      typed = typed.slice(0, -1);
    } else if (event.text >= " " && event.key !== Qt.Key_Delete) {
      typed += event.text;
    }
  }

  function refuse(): void {
    typed = "";
    rejected();
  }

  PersistentProperties {
    id: state
    reloadableId: "locker"
    property bool locked: false
  }

  PamContext {
    id: pam
    config: "swaylock"
    onPamMessage: if (responseRequired) respond(root.typed)
    onError: root.refuse()
    onCompleted: result => {
      if (result !== PamResult.Success) return root.refuse();
      root.typed = "";
      root.leaving = true;
    }
  }

  Timer {
    interval: 600
    running: root.leaving
    onTriggered: {
      state.locked = false;
      root.leaving = false;
    }
  }

  Process {
    running: true
    command: ["hyprctl", "hyprpaper", "listactive"]
    stdout: StdioCollector {
      onStreamFinished: root.wallpaper = text.split("\n")[0].split(": ")[1] ?? ""
    }
  }

  GlobalShortcut {
    appid: "aard"
    name: "lock"
    description: "lock the session"
    onPressed: root.lock()
  }

  IpcHandler {
    target: "lock"
    function lock(): void { root.lock(); }
  }
}
