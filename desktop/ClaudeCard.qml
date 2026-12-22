import QtQuick
import qs.components
import qs.services

Card {
  title: "Claude"
  visible: Claude.limits !== null

  function resets(window, format) {
    return Qt.formatDateTime(new Date(window.resets_at * 1000), format);
  }

  MeterRow { label: "5h"; value: (Claude.session?.used_percentage ?? 0) / 100; scarce: true }
  MeterRow { label: "7d"; value: (Claude.week?.used_percentage ?? 0) / 100; scarce: true }

  InfoRow { visible: Claude.session !== null; label: "5h resets"; value: visible ? resets(Claude.session, "HH:mm") : "" }
  InfoRow { visible: Claude.week !== null; label: "7d resets"; value: visible ? resets(Claude.week, "ddd HH:mm") : "" }
}
