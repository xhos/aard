import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  id: card
  readonly property int year: Time.date.getFullYear()
  readonly property int month: Time.date.getMonth()
  readonly property int today: Time.date.getDate()
  readonly property var cells: {
    const first = (new Date(year, month, 1).getDay() + 6) % 7;
    const days = new Date(year, month + 1, 0).getDate();
    const out = [];
    for (let i = 0; i < first; i++) out.push(0);
    for (let d = 1; d <= days; d++) out.push(d);
    while (out.length % 7) out.push(0);
    return out;
  }

  Label {
    text: Qt.formatDateTime(Time.date, "MMMM yyyy")
    caps: true
    dim: true
  }

  Grid {
    id: grid
    Layout.fillWidth: true
    columns: 7
    readonly property real cell: width / 7

    Repeater {
      model: ["M", "T", "W", "T", "F", "S", "S"]
      Text {
        required property string modelData
        required property int index
        width: grid.cell
        height: 22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: modelData
        color: index >= 5 ? Qt.alpha(Theme.muted, 0.6) : Theme.muted
        font.family: Theme.mono
        font.pixelSize: 10
      }
    }

    Repeater {
      model: card.cells
      Item {
        id: day
        required property int modelData
        required property int index
        readonly property bool isToday: modelData === card.today
        width: grid.cell
        height: 28

        Rectangle {
          anchors.centerIn: parent
          visible: day.isToday
          width: 24
          height: 24
          radius: 12
          color: Theme.fg
        }

        Text {
          anchors.centerIn: parent
          visible: day.modelData > 0
          text: day.modelData
          color: day.isToday ? "#000000" : day.index % 7 >= 5 ? Theme.muted : Theme.text
          font.family: Theme.mono
          font.pixelSize: 12
          font.weight: day.isToday ? Font.DemiBold : Font.Normal
        }
      }
    }
  }
}
