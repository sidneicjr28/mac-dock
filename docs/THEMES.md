# Themes

A theme sets the dock's look: sizes, colors, glass, and how window previews are laid out.
It can also replace two parts of the UI with its own QML: the **bar background** and the
**window preview panel**. Pinned apps, position, auto-hide and other behavior stay the user's.

Users manage themes in *Settings → Themes*: apply one, save changes over a theme or as a new
one, revert, import, export and delete. **Default** is built in and always restores the
standard look. Switching away from unsaved changes keeps them as the *Unsaved changes* theme.

## Included themes

![The ten included themes](themes.png)

These ship in [`themes/`](../themes). They are read-only: changes to one are saved as a new theme
(which keeps its components), and they can't be deleted.

| Theme | Look | Custom QML |
|---|---|---|
| Graphite | Dark, solid, compact; list previews | |
| Frost | Bright frosted liquid glass for light wallpapers | |
| Neon Strip | Dark bar with a neon edge; film-strip previews | bar, previews |
| Sunset | Orange-to-pink gradient bar; grid previews | bar |
| Ocean | Deep blue liquid glass, cyan accents | |
| Minimal Flat | No blur, glass or magnification | |
| Retro Terminal | Phosphor-green CRT bar; previews as a terminal listing | bar, previews |
| Big Pill | Large icons in a round pill; big preview cards | |
| Paper | Matte off-white sheet | bar |
| Aurora | Northern-lights gradient that drifts while hovered | bar |

Contributions of new ones are welcome: add a folder under `themes/`.

## Layout on disk

Installed themes live in `~/.config/mac-dock/themes/`, one folder each:

```
~/.config/mac-dock/themes/neon-strip/
├── theme.json
├── Bar.qml        (optional)
└── Previews.qml   (optional)
```

A theme with no components can also be a single `<id>.json` file there. An installed theme
can't reuse the id of an included one. [`themes/neon-strip`](../themes/neon-strip) and
[`themes/retro-terminal`](../themes/retro-terminal) are complete examples with both components.

## theme.json

```json
{
    "name": "Neon Strip",
    "author": "you",
    "description": "One line shown in Settings",
    "version": "1.0",
    "values": { "cornerRadius": 14, "bgColor": "#0d0b1a", "previewLayout": "row" },
    "components": { "bar": "Bar.qml", "previews": "Previews.qml" }
}
```

Only `name` is required. Keys missing from `values` take their default, so a theme always
describes the whole look. Unknown keys, or values of the wrong type, are ignored.

| Key | Type | Default | Notes |
|---|---|---|---|
| `iconSize` | int | 48 | |
| `magnification` | number | 1.75 | 1 = off |
| `padding` | int | 8 | Space between the icons and the bar's edge |
| `spacing` | int | 6 | Between icons |
| `cornerRadius` | int | 22 | Also the blur's corner radius |
| `bgColor` | `"#rrggbb"` | `#000000` | Bar tint |
| `bgOpacity` | number 0–1 | 0 | |
| `blur` | bool | true | Background blur behind the bar |
| `blurStrength` | int 1–15 | 4 | Glass KWin effect only |
| `glassStyle` | `liquid` \| `classic` | `liquid` | Built-in bar only |
| `rimOpacity` | number 0–2 | 1 | Glass intensity, built-in bar only |
| `dotColor` | `"#rrggbb"` | `#ffffff` | Open-app indicator |
| `previewLayout` | `auto` \| `row` \| `column` \| `grid` \| `list` | `auto` | `auto`: along the dock. Built-in panel only |
| `previewCardWidth` | int | 220 | |
| `previewCardHeight` | int | 170 | Not used by `list` |
| `previewColumns` | int | 3 | `grid` only |
| `previewRadius` | int | 14 | |
| `previewBgColor` | `"#rrggbb"` | `#1f1f24` | |
| `previewBgOpacity` | number 0–1 | 0.92 | |
| `previewTextColor` | `"#rrggbb"` | `#f2f2f2` | |
| `previewShowHeader` | bool | true | App name above the previews |
| `previewShowTitles` | bool | true | Window titles under the previews |

## Components

Components are plain QML files, loaded in the dock's process: **a theme runs code**, so only
install themes you trust. If a component fails to load, the dock logs the error
(`qs log -p <dock folder>`) and falls back to the built-in one. The built-in files are the
reference implementations:
[`dock/BarBackground.qml`](../dock/BarBackground.qml) and
[`dock/PreviewContent.qml`](../dock/PreviewContent.qml).

### `bar`: the bar background

Drawn behind the icons, sized to the bar. Gets one required property:

```qml
required property var dock
```

| `dock.` | |
|---|---|
| `config` | Every setting, by the keys above (plus `position`, `autoHide`, …) |
| `cornerRadius` | The radius in use (clamped to half the bar's thickness) |
| `edge`, `vertical` | `bottom` \| `top` \| `left` \| `right`, and whether that's a side |
| `hovering`, `dragging` | Pointer over the dock; an icon being dragged |
| `iconSize`, `barHeight` | In pixels, after per-screen scaling |
| `screen` | The Quickshell screen |

The blur is drawn by KWin as a rounded rectangle of `cornerRadius` behind the bar, whatever the
component draws. For other shapes, set `"blur": false`.

### `previews`: the window preview panel

The content of the popup that opens when an open app's icon is hovered. The popup takes the
root item's `implicitWidth` × `implicitHeight`. Gets one required property:

```qml
required property var previews
```

| `previews.` | |
|---|---|
| `windows` | That app's windows: `{ uuid, title, appId, active, minimized }` |
| `appName`, `appIcon` | For headers and for windows without a snapshot |
| `thumbFor(w)` | Snapshot URL, or `""` (minimized, not captured yet, or capture refused) |
| `activate(w)` | Focuses the window and closes the panel |
| `close(w)` | Closes the window |
| `config` | Every setting |
| `edge`, `vertical` | Where the dock is |
| `maxWidth`, `maxHeight` | Room on screen; shrink to fit |

Snapshots arrive asynchronously; bind to `thumbFor(w)` so they show up when ready.

## Making a theme

1. Start from the look you want in *Settings → Appearance*, then *Themes → Save as new theme*.
   That writes `~/.config/mac-dock/themes/<id>/theme.json`.
2. Add `Bar.qml` and/or `Previews.qml` next to it, and list them under `components`.
3. Reload after each edit: *Themes → Reload*, or

   ```sh
   qs -p <dock folder> ipc call dock reloadTheme   # re-reads the files, re-applies the theme
   ```

4. Share it: *Themes → ⇪* exports the folder to your home folder; others import it with
   *Themes → Import*.

The same operations from a shell:

```sh
python3 bridge/themes.py import ~/Downloads/neon-strip   # folder or theme.json
python3 bridge/themes.py list
python3 bridge/themes.py export neon-strip ~/Desktop
qs -p <dock folder> ipc call dock themes                 # installed, * = active
qs -p <dock folder> ipc call dock applyTheme neon-strip
qs -p <dock folder> ipc call dock saveThemeAs "My look"
```
