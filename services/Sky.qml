pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs

Singleton {
  id: root

  readonly property int month: Time.date.getMonth()
  readonly property string season: ["winter", "spring", "summer", "autumn"][Math.floor((month + 1) % 12 / 3)]
  readonly property bool winter: season === "winter"

  readonly property ShellScreen screen: Quickshell.screens.find(s => s.name === Theme.mainOutput) ?? null
  readonly property bool open: screen !== null && !Hypr.covered(0, 0, screen.width, screen.height)
  readonly property bool live: open || Locker.locked

  readonly property int minute: Time.date.getTime() / 60000
  readonly property real day: ramp(sinceRise(), -35, 45) * ramp(-sinceSet(), -35, 45)
  readonly property real dusk: Math.max(glow(sinceRise()), glow(sinceSet()))
  readonly property color light: mix(mix("#d2dcf4", "#fbfdff", day), "#ffe6dc", dusk)
  readonly property color shade: mix(mix("#6a7ba6", "#9eb8db", day), "#a294c0", dusk)

  readonly property bool playing: Mpris.players.values.some(p => p.identity === "Spotify" && p.isPlaying)
  readonly property PwNode music: Pipewire.nodes.values.find(n => n.isStream && n.name === "spotify") ?? null

  readonly property alias dancing: taste.dancing

  property real time: 0
  property real shimmer: 0
  property real beat: 0
  property real settled: 0.55
  property real loudest: 0
  property real quietest: 1

  function sinceRise(): real {
    return minute - (Weather.days[Weather.today]?.sunrise ?? 0) / 60000;
  }

  function sinceSet(): real {
    return minute - (Weather.days[Weather.today]?.sunset ?? Infinity) / 60000;
  }

  function ramp(value, from, to): real {
    const t = Math.min(1, Math.max(0, (value - from) / (to - from)));
    return t * t * (3 - 2 * t);
  }

  function glow(minutes): real {
    return Math.exp(-Math.pow(minutes / 40, 2));
  }

  function mix(from, to, amount): color {
    return Qt.tint(from, Qt.alpha(to, amount));
  }

  function dance(): void {
    taste.dancing = !taste.dancing;
  }

  function listen(level): void {
    loudest = Math.max(level, loudest - 0.004);
    quietest = Math.min(level, quietest + 0.004);
    const range = loudest - quietest;
    const hit = range > 0.04 ? Math.pow((level - quietest) / range, 3) : 0;
    beat = Math.max(hit, beat * 0.86);
  }

  PersistentProperties {
    id: taste
    reloadableId: "taste"
    property bool dancing: false
  }

  PwObjectTracker { objects: root.music ? [root.music] : [] }

  PwNodePeakMonitor {
    id: ear
    node: root.music
    enabled: root.dancing && root.playing && root.live
  }

  Timer {
    interval: 25
    repeat: true
    running: root.live
    onTriggered: {
      root.listen(ear.enabled ? ear.peak : 0);
      root.time = (root.time + 0.025 * (1 + 1.5 * root.beat)) % 3600;
    }
  }

  Timer {
    interval: 100
    repeat: true
    running: root.live
    onTriggered: root.shimmer = (root.shimmer + 0.1) % 3600
  }

  Timer {
    interval: 5000
    repeat: true
    running: root.winter
    onTriggered: root.settled = Math.min(1, root.settled + 0.003)
  }
}
