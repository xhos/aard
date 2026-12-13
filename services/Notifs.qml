pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
  id: root

  property bool dnd: false
  property var popups: []
  property int unread: 0
  property var times: ({})
  readonly property var history: server.trackedNotifications.values.slice().reverse()

  // quickshell hands expireTimeout over in ms
  function timeout(n): int {
    if (n.urgency === NotificationUrgency.Critical) return 0;
    return n.expireTimeout > 0 ? Math.min(n.expireTimeout, 30000) : 4000;
  }

  function hide(n): void {
    popups = popups.filter(p => p !== n);
    if (n.transient) n.expire();
  }

  function dismiss(n): void {
    popups = popups.filter(p => p !== n);
    n.dismiss();
  }

  function activate(n): void {
    const action = n.actions.find(a => a.identifier === "default");
    if (action) action.invoke();
    else dismiss(n);
  }

  function clear(): void {
    popups = [];
    for (const n of server.trackedNotifications.values.slice()) n.dismiss();
  }

  function seen(): void {
    unread = 0;
  }

  function osd(n): bool {
    const key = n.hints["x-canonical-private-synchronous"];
    if (key === undefined) return false;
    const s = `${key} ${n.summary}`.toLowerCase();
    const kind = s.includes("mic") ? "mic" : s.includes("bright") ? "brightness" : s.includes("vol") ? "volume" : "";
    if (!kind) return false;
    const muted = /mute|\boff\b/.test(n.summary.toLowerCase());
    Osd.show(kind, n.hints.value !== undefined ? n.hints.value / 100 : muted ? 0 : 1, muted);
    return true;
  }

  NotificationServer {
    id: server
    keepOnReload: true
    persistenceSupported: true
    bodySupported: true
    actionsSupported: true
    imageSupported: true
    extraHints: ["x-canonical-private-synchronous", "value"]

    onNotification: n => {
      if (root.osd(n)) return;
      n.tracked = true;
      root.times[n.id] = Date.now();
      n.closed.connect(() => root.popups = root.popups.filter(p => p !== n));
      if (!root.dnd || n.urgency === NotificationUrgency.Critical)
        root.popups = [n].concat(root.popups.filter(p => p !== n)).slice(0, 3);
      if (Drawers.current !== "notifications") root.unread++;
    }
  }
}
