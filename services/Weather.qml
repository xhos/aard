pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  property var now: null
  property var days: []
  readonly property int today: days.findIndex(d => d.date.toDateString() === Time.date.toDateString())

  readonly property var snowfall: ({ 71: 0.65, 73: 0.8, 75: 1, 77: 0.65, 85: 0.75, 86: 1 })
  readonly property var rainfall: ({
    51: 0.25, 53: 0.35, 55: 0.45, 56: 0.3, 57: 0.45, 61: 0.5, 63: 0.75, 65: 1, 66: 0.5, 67: 1,
    80: 0.5, 81: 0.75, 82: 1, 95: 1, 96: 1, 99: 1
  })

  function sky(code, day): var {
    if (code <= 1) return { name: "Clear", glyph: day ? "\u{F0599}" : "\u{F0594}" };
    if (code === 2) return { name: "Partly cloudy", glyph: day ? "\u{F0595}" : "\u{F0F31}" };
    if (code === 3) return { name: "Cloudy", glyph: "\u{F0590}" };
    if (code <= 48) return { name: "Fog", glyph: "\u{F0591}" };
    if (code <= 57) return { name: "Drizzle", glyph: "\u{F0597}" };
    if (code <= 67) return { name: "Rain", glyph: "\u{F0597}" };
    if (code <= 77 || code === 85 || code === 86) return { name: "Snow", glyph: "\u{F0598}" };
    if (code <= 82) return { name: "Showers", glyph: "\u{F0596}" };
    return { name: "Storm", glyph: "\u{F0593}" };
  }

  Feed {
    url: "https://api.open-meteo.com/v1/forecast?latitude=43.65&longitude=-79.38&timezone=auto&forecast_days=5"
      + "&current=temperature_2m,weather_code,is_day&daily=sunrise,sunset,weather_code,temperature_2m_max,temperature_2m_min"
    every: 1800000
    onReceived: text => {
      const { current, daily } = JSON.parse(text);
      root.now = Object.assign({
        temp: Math.round(current.temperature_2m),
        snow: root.snowfall[current.weather_code] ?? 0,
        rain: root.rainfall[current.weather_code] ?? 0,
        fog: [45, 48].includes(current.weather_code) ? 1 : 0,
        cover: { 0: 0, 1: 0.15, 2: 0.5 }[current.weather_code] ?? 1,
        storm: current.weather_code >= 95 ? 1 : 0
      }, root.sky(current.weather_code, current.is_day));
      root.days = daily.time.map((date, i) => ({
        date: new Date(`${date}T12:00`),
        sunrise: new Date(daily.sunrise[i]).getTime(),
        sunset: new Date(daily.sunset[i]).getTime(),
        high: Math.round(daily.temperature_2m_max[i]),
        low: Math.round(daily.temperature_2m_min[i]),
        glyph: root.sky(daily.weather_code[i], true).glyph
      }));
    }
  }
}
