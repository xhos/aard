import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  id: card
  title: "GitHub"
  detail: `${Github.total} past year`
  visible: Github.days.length > 0

  readonly property int weeks: 33
  readonly property int cell: 8
  readonly property int weekday: visible ? (new Date(`${Github.days[Github.days.length - 1].date}T12:00`).getDay() + 6) % 7 : 0

  Item {
    Layout.fillWidth: true
    implicitHeight: 7 * card.cell

    Repeater {
      model: Github.days.slice(-(card.weeks - 1) * 7 - card.weekday - 1)
      Rectangle {
        required property var modelData
        required property int index
        x: Math.floor(index / 7) * card.cell + (card.cell - width) / 2
        y: index % 7 * card.cell + (card.cell - height) / 2
        width: modelData.level > 0 ? 5 : 2.5
        height: width
        radius: width / 2
        color: modelData.level > 0 ? Qt.alpha(Theme.fg, 0.2 + modelData.level * 0.2) : Theme.dotOff
      }
    }
  }
}
