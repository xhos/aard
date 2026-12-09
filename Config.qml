pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property string diskPath: "/persist"
  readonly property string terminal: "ghostty"

  function popup(app) {
    Quickshell.execDetached(["uwsm-app", "--", terminal, "--gtk-single-instance=false",
      `--class=com.mitchellh.ghostty.${app}`, "-e", app]);
  }

  function run(cmd) {
    Quickshell.execDetached(["sh", "-c", cmd]);
  }
}
