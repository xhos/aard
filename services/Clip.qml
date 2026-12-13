pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// cliphist history; image thumbnails are decoded once into the runtime dir
Singleton {
  id: root

  property var entries: []
  readonly property string thumbs: `${Quickshell.env("XDG_RUNTIME_DIR")}/aard-clip`

  function refresh(): void {
    list.running = true;
  }

  function copy(entry): void {
    Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy --type "$2"', "sh", entry.id, entry.mime]);
  }

  // terminals take ctrl+shift+v
  readonly property string pasteLua: `
    local c = (hl.get_active_window() or {}).class or ""
    local term = false
    for _, t in ipairs({ "ghostty", "foot", "kitty", "alacritty", "wezterm" }) do
      if c:find(t, 1, true) then term = true end
    end
    hl.dispatch(hl.dsp.send_shortcut({ mods = term and "CTRL SHIFT" or "CTRL", key = "V" }))`

  // the sleep lets focus return from the drawer and wl-copy take the selection
  function paste(entry): void {
    Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy --type "$2"; sleep 0.05; hyprctl eval "$3"', "sh", entry.id, entry.mime, pasteLua]);
  }

  function remove(entry): void {
    Quickshell.execDetached(["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist delete', "sh", entry.id]);
    entries = entries.filter(e => e !== entry);
  }

  function parse(line: string): var {
    const tab = line.indexOf("\t");
    const id = line.slice(0, tab);
    const text = line.slice(tab + 1);
    const img = text.match(/^\[\[ binary data (.+) (\w+) (\d+)x(\d+) \]\]$/);
    if (img)
      return { id, text: `${img[3]} × ${img[4]}`, size: img[1], image: `file://${thumbs}/${id}`, mime: `image/${img[2]}`, ratio: img[3] / img[4], key: `image ${img[2]} ${img[3]}x${img[4]}` };
    const colour = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(text) ? text : "";
    return { id, text, colour, mime: "text/plain;charset=utf-8", key: text.toLowerCase() };
  }

  Component.onCompleted: refresh()

  // refresh in the background so the list is current before it's opened
  Process {
    running: true
    command: ["wl-paste", "--watch", "echo"]
    stdout: SplitParser { onRead: settle.restart() }
  }

  Timer {
    id: settle
    interval: 250
    onTriggered: root.refresh()
  }

  Process {
    id: list
    command: ["sh", "-c", `
      mkdir -p "$1"
      cliphist -preview-width 400 list | while IFS= read -r l; do
        printf '%s\\n' "$l"
        case "$l" in *"	[[ binary data "*)
          id=\${l%%"	"*}
          [ -s "$1/$id" ] || cliphist decode "$id" > "$1/$id"
        esac
      done`, "sh", root.thumbs]
    stdout: StdioCollector {
      onStreamFinished: root.entries = text.split("\n").filter(l => l.includes("\t")).map(root.parse)
    }
  }
}
