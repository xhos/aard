pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  readonly property string user: "xhos"
  property var days: []
  property string total: ""

  Feed {
    url: `https://github.com/users/${root.user}/contributions`
    every: 3600000
    onReceived: text => {
      root.total = text.match(/([\d,]+)\s+contributions?\s+in the last year/)[1];
      root.days = text.match(/<td[^>]*data-date[^>]*>/g)
        .map(cell => ({ date: cell.match(/data-date="([^"]+)"/)[1], level: Number(cell.match(/data-level="(\d)"/)[1]) }))
        .sort((a, b) => a.date.localeCompare(b.date));
    }
  }
}
