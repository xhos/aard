//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.bar
import qs.desktop
import qs.drawers
import qs.frame

ShellRoot {
  id: root

  readonly property ShellScreen main: {
    for (const s of Quickshell.screens)
      if (s.name === Theme.mainOutput) return s;
    return Quickshell.screens[0] ?? null;
  }

  Bar { screen: root.main }
  Edges { screen: root.main }
  Corners { screen: root.main }
  Clipboard { screen: root.main }
  ControlCenter { screen: root.main }
  HotCorner { screen: root.main }
  OsdView { screen: root.main }

  Snowfall { screen: root.main }

  Widgets {
    screen: root.main
    side: "left"
    cardWidth: 260
    ClockCard {}
    CalendarCard {}
    MediaCard {}
  }

  Widgets {
    screen: root.main
    side: "right"
    cardWidth: 340
    TailnetCard {}
    SystemCard {}
    NetCard {}
  }
}
