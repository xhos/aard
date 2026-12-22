import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  id: card
  title: Qt.formatDateTime(Time.date, "MMMM yyyy")

  readonly property int year: Time.date.getFullYear()
  readonly property int month: Time.date.getMonth()
  readonly property int today: Time.date.getDate()
  readonly property int minute: Time.date.getTime() / 60000
  readonly property int lead: (new Date(year, month, 1).getDay() + 6) % 7
  readonly property int days: new Date(year, month + 1, 0).getDate()
  readonly property real horizon: new Date(year, month, today + 11).getTime()
  readonly property var upcoming: Agenda.events.filter(e => e.end > minute * 60000 && e.start < horizon).slice(0, 4)

  function busy(day) {
    const from = new Date(year, month, day).getTime();
    const to = new Date(year, month, day + 1).getTime();
    return Agenda.events.some(e => e.start < to && e.end > from);
  }

  function when(event) {
    const now = minute * 60000;
    const start = new Date(event.start);
    if (event.start <= now) return event.allDay ? "Today" : "Now";
    const time = event.allDay ? "" : " HH:mm";
    if (event.start < new Date(year, month, today + 1).getTime()) return Qt.formatDateTime(start, "HH:mm");
    if (event.start < new Date(year, month, today + 7).getTime()) return Qt.formatDateTime(start, `ddd${time}`);
    return Qt.formatDateTime(start, "d MMM");
  }

  TextMetrics {
    id: ink
    text: card.today
    font.family: Theme.mono
    font.pixelSize: Theme.body
    readonly property real drift: advanceWidth / 2 - tightBoundingRect.x - tightBoundingRect.width / 2
  }

  Grid {
    id: grid
    Layout.fillWidth: true
    columns: 7
    readonly property real cell: width / 7

    Repeater {
      model: ["M", "T", "W", "T", "F", "S", "S"]
      Label {
        required property string modelData
        width: grid.cell
        height: 24
        horizontalAlignment: Text.AlignHCenter
        text: modelData
        small: true
        dim: true
      }
    }

    Repeater {
      model: card.lead + card.days
      Item {
        id: cell
        required property int index
        readonly property int day: index - card.lead + 1
        readonly property bool isToday: day === card.today
        width: grid.cell
        height: 32

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.verticalCenter: number.verticalCenter
          visible: cell.isToday
          width: 24
          height: 24
          radius: 12
          color: Theme.fg
        }

        Label {
          id: number
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.horizontalCenterOffset: cell.isToday ? ink.drift : 0
          y: 4
          visible: cell.day > 0
          text: cell.day
          dim: cell.index % 7 >= 5
          color: cell.isToday ? Theme.ink : dim ? Theme.muted : Theme.text
        }

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          y: 26
          visible: cell.day > 0 && card.busy(cell.day)
          width: 4
          height: 4
          radius: 2
          color: Theme.fg
        }
      }
    }
  }

  Rectangle {
    Layout.fillWidth: true
    visible: card.upcoming.length > 0
    implicitHeight: 1
    color: Theme.line
  }

  Repeater {
    model: card.upcoming
    RowLayout {
      id: row
      required property var modelData
      spacing: 12
      Label {
        Layout.preferredWidth: 72
        text: card.when(row.modelData)
        small: true
        dim: true
      }
      Label {
        Layout.fillWidth: true
        text: row.modelData.title
      }
    }
  }
}
