import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

Card {
  title: "Toronto"
  detail: Weather.now?.name ?? ""
  visible: Weather.now !== null

  backdrop: ShaderEffect {
    readonly property real rain: Weather.now?.rain ?? 0
    readonly property real snow: Weather.now?.snow ?? 0
    readonly property real fog: Weather.now?.fog ?? 0
    readonly property real cover: Weather.now?.cover ?? 0
    readonly property real storm: Weather.now?.storm ?? 0
    readonly property real day: Sky.day
    readonly property real time: rain + snow + storm > 0 ? Sky.time : Sky.shimmer
    readonly property color light: Sky.light
    readonly property size size: Qt.size(width, height)
    anchors.fill: parent
    fragmentShader: Qt.resolvedUrl("../shaders/weather.frag.qsb")
  }

  RowLayout {
    spacing: 4
    Text {
      text: Weather.now?.temp ?? ""
      color: Theme.fg
      font.family: Theme.dot
      font.pixelSize: Theme.display
    }
    Label {
      Layout.fillWidth: true
      Layout.alignment: Qt.AlignTop
      Layout.topMargin: 22
      text: "°C"
      dim: true
    }
    Text {
      text: Weather.now?.glyph ?? ""
      color: Theme.fg
      font.family: Theme.icons
      font.pixelSize: 44
    }
  }

  Repeater {
    model: Weather.days.slice(Weather.today, Weather.today + 4)
    RowLayout {
      id: row
      required property var modelData
      required property int index
      spacing: 12
      Label {
        Layout.fillWidth: true
        text: row.index === 0 ? "Today" : Qt.formatDate(row.modelData.date, "ddd")
        small: true
        dim: true
      }
      Text {
        text: row.modelData.glyph
        color: Theme.text
        font.family: Theme.icons
        font.pixelSize: 14
      }
      Label {
        Layout.preferredWidth: 32
        horizontalAlignment: Text.AlignRight
        text: `${row.modelData.low}°`
        small: true
        dim: true
      }
      Label {
        Layout.preferredWidth: 32
        horizontalAlignment: Text.AlignRight
        text: `${row.modelData.high}°`
        small: true
      }
    }
  }
}
