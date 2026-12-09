pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  // "", "recording" or "transcribing"
  property string whisper: ""
  property bool screenRecording: false

  Timer {
    interval: 1000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: proc.running = true
  }

  Process {
    id: proc
    command: ["sh", "-c", `
      d=/tmp/whisper-dictate
      if [ -f $d/transcribing.flag ]; then w=transcribing
      elif [ -f $d/recording.pid ] && kill -0 "$(cat $d/recording.pid)" 2>/dev/null; then w=recording
      else w=-; fi
      pgrep -x wf-recorder >/dev/null && r=1 || r=0
      echo "$w $r"`]
    stdout: StdioCollector {
      onStreamFinished: {
        const [w, r] = text.trim().split(" ");
        root.whisper = w === "-" ? "" : w;
        root.screenRecording = r === "1";
      }
    }
  }
}
