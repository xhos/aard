import QtQuick
import qs
import qs.components
import qs.services

Column {
  BarIcon {
    visible: Status.screenRecording
    glyph: 0xF044A
    tint: Theme.urgent
    tip: "screen recording"
    onClicked: Config.run("recorder")
  }

  BarIcon {
    visible: Status.whisper !== ""
    glyph: Status.whisper === "transcribing" ? 0xF09AA : 0xF036C
    tint: Status.whisper === "transcribing" ? Theme.amber : Theme.urgent
    tip: Status.whisper === "transcribing" ? "transcribing…" : "dictating…"
    onClicked: Config.run("whspr")
  }

  BarIcon {
    visible: Notifs.unread > 0 || Notifs.dnd
    glyph: Notifs.dnd ? 0xF009B : 0xF009A
    dim: Notifs.dnd
    tip: Notifs.dnd ? "do not disturb" : `${Notifs.unread} new`
    onClicked: Drawers.toggle("notifications")
  }
}
