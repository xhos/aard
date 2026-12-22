import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  id: card
  visible: Sys.iface !== ""
  title: Sys.iface
  detail: `↓ ${Sys.fmtRate(Sys.rx)}  ↑ ${Sys.fmtRate(Sys.tx)}`

  Canvas {
    id: graph
    readonly property real cell: 8
    readonly property int rows: 6

    Layout.fillWidth: true
    implicitHeight: rows * cell

    onPaint: {
      const ctx = getContext("2d");
      ctx.reset();
      const cols = Math.floor(width / cell);
      const rx = Sys.rxHistory.slice(-cols), tx = Sys.txHistory.slice(-cols);
      const peak = Math.max(64 * 1024, ...rx, ...tx);
      const level = v => v <= 0 ? 0 : Math.max(1, Math.round(Math.sqrt(v / peak) * rows));
      const offset = cols - rx.length;

      for (let c = 0; c < cols; c++) {
        const i = c - offset;
        const r = i >= 0 ? level(rx[i]) : 0;
        const t = i >= 0 ? level(tx[i]) : 0;
        for (let row = 0; row < rows; row++) {
          const fromBottom = rows - row;
          const x = c * cell + cell / 2, y = row * cell + cell / 2;
          let size = 1.2, color = Theme.dotOff;
          if (fromBottom <= r) {
            size = 2.4;
            color = Theme.fg;
          } else if (fromBottom === t) {
            size = 2;
            color = Theme.muted;
          }
          ctx.fillStyle = color;
          ctx.beginPath();
          ctx.arc(x, y, size, 0, Math.PI * 2);
          ctx.fill();
        }
      }
    }

    Connections {
      target: Sys
      function onRxHistoryChanged() { graph.requestPaint(); }
    }
    onWidthChanged: requestPaint()
  }
}
