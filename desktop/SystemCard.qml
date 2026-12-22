import QtQuick
import qs.components
import qs.services

Card {
  title: Sys.hostname
  detail: `up ${Sys.fmtUptime(Sys.uptime)}`

  MeterRow { label: "CPU"; value: Sys.cpu }
  MeterRow { label: "GPU"; value: Sys.gpu }
  MeterRow { label: "RAM"; value: Sys.ram; scarce: true }
  MeterRow { label: "VRAM"; value: Sys.vram; scarce: true }
  MeterRow { label: "Disk"; value: Sys.disk; scarce: true }

  InfoRow { label: "GPU temp"; value: `${Sys.gpuTemp}°C` }
}
