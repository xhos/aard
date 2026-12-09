import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.components
import qs.services

Card {
  id: card
  spacing: 12

  component MeterRow: RowLayout {
    id: row
    property string label
    property real value
    property string detail: `${Math.round(value * 100)}%`
    property color tint: value >= 0.9 ? Theme.urgent : value >= 0.75 ? Theme.amber : Theme.fg
    spacing: 14

    Label {
      Layout.preferredWidth: 40
      text: row.label
    }
    DotMeter {
      Layout.fillWidth: true
      value: row.value
      color: row.tint
    }
    Label {
      Layout.preferredWidth: 44
      horizontalAlignment: Text.AlignRight
      text: row.detail
      color: row.tint
    }
  }

  component Info: RowLayout {
    id: info
    property string label
    property string value
    Label {
      Layout.fillWidth: true
      text: info.label
      dim: true
      font.pixelSize: 12
    }
    Label {
      text: info.value
    }
  }

  RowLayout {
    Label {
      Layout.fillWidth: true
      text: Sys.hostname
      font.pixelSize: 14
    }
    Rectangle {
      implicitWidth: 7
      implicitHeight: 7
      radius: 3.5
      color: Theme.fg
    }
  }

  MeterRow { label: "CPU"; value: Sys.cpu }
  MeterRow { label: "RAM"; value: Sys.ram }
  MeterRow { visible: Sys.hasGpu; label: "GPU"; value: Sys.gpu }
  MeterRow { visible: Sys.hasGpu; label: "VRAM"; value: Sys.vram }
  MeterRow { label: "Disk"; value: Sys.disk }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: 1
    color: Theme.line
  }

  Info { visible: Sys.hasGpu; label: "GPU temp"; value: `${Sys.gpuTemp}°C` }
  Info { label: "Memory"; value: `${(Sys.ramUsed / 1073741824).toFixed(1)} / ${(Sys.ramTotal / 1073741824).toFixed(0)} GiB` }
  Info { label: "Up"; value: Sys.fmtUptime(Sys.uptime) }
}
