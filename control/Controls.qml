import QtQuick

Column {
  id: controls

  // the one folded out
  property string expanded: ""

  function fold(name: string): void {
    expanded = expanded === name ? "" : name;
  }

  spacing: 2

  AudioTile {
    expanded: controls.expanded === "output"
    onExpand: controls.fold("output")
  }

  AudioTile {
    input: true
    expanded: controls.expanded === "input"
    onExpand: controls.fold("input")
  }

  WifiTile {
    expanded: controls.expanded === "wifi"
    onExpand: controls.fold("wifi")
  }

  BluetoothTile {
    expanded: controls.expanded === "bluetooth"
    onExpand: controls.fold("bluetooth")
  }
}
