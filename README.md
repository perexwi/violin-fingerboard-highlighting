# Violin Fingerboard Highlighting

A read-only MuseScore plugin that shows the violin fingerboard and highlights
every possible string/position for the notes currently selected in the score,
or a single best position per note.

![Light theme](docs/screenshot-light.png)

![Dark theme](docs/screenshot-dark.png)

## Features

- Shows all four violin strings: G3, D4, A4, E5.
- One cell per semitone, with a visible nut and string labels.
- Highlights every possible position for each selected pitch by default,
  including duplicate pitches that appear on more than one string.
- **One position per note** mode marks a single best spot for each pitch, with
  an option to prefer stopped notes over open strings.
- Gives each selected pitch a distinct color, cycling through eight colors, so
  notes sharing a string stay easy to tell apart.
- Supports a single note, multiple notes, a chord, or a range selection.
- Preserves the selected note's enharmonic spelling (for example A-flat rather
  than G-sharp) in the highlight labels.
- Range selector for 12, 24, or 30 semitones.
- Zoom in and zoom out buttons for the fingerboard.
- A reference Positions ladder for 1st through 7th position, with finger
  numbers 1-4 aligned to the semitone grid.
- An Options menu with the fingering options plus toggles for the positions
  ladder, note names, semitone ruler, grid lines, and position connectors.
- A resizable window with horizontal scrolling when the panel is narrower
  than the fingerboard.
- Light and dark themes.
- Does not modify the score and never creates undo history.

## Installation

Build the installable packages first:

```bash
./tools/package.sh
```

`tools/package.sh` is a POSIX bash script. It runs on Linux and macOS, and on
Windows from Git Bash or WSL. If bash is unavailable, copy the files by hand and
keep the same `ui/` layout inside each package, including the icon and
`LICENSE`.

This creates:

```text
dist/legacy/violin-fingerboard-highlighting/
dist/extension/violin_fingerboard_highlighting/
dist/releases/*.zip
```

The release archives are zipped copies of the two package folders. They are
skipped when `zip` is not installed.

### Legacy plugin (MuseScore 4.7.x)

Copy the legacy package into the MuseScore plugins directory:

| OS | Default plugins directory |
| --- | --- |
| Windows | `%USERPROFILE%\Documents\MuseScore4\Plugins` |
| macOS | `~/Documents/MuseScore4/Plugins` |
| Linux | `~/Documents/MuseScore4/Plugins` |

Linux / macOS:

```bash
mkdir -p ~/Documents/MuseScore4/Plugins
cp -r dist/legacy/violin-fingerboard-highlighting ~/Documents/MuseScore4/Plugins/
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Force "$HOME\Documents\MuseScore4\Plugins" | Out-Null
Copy-Item -Recurse dist/legacy/violin-fingerboard-highlighting "$HOME\Documents\MuseScore4\Plugins"
```

Restart MuseScore, open **Plugins > Manage plugins...**, find
**Violin Fingerboard Highlighting**, and click **Enable**. Launch it afterwards
from **Plugins > Composing/arranging tools**.

### Extension form (MuseScore 4.7.x / 5.x)

Copy the extension package into the extensions directory:

| OS | Default extensions directory |
| --- | --- |
| Windows | `%LOCALAPPDATA%\MuseScore\MuseScore4\extensions` |
| macOS | `~/Library/Application Support/MuseScore/MuseScore4/extensions` |
| Linux | `~/.local/share/MuseScore/MuseScore4/extensions` |

Create the directory if it does not exist, then copy the package into it.
Linux:

```bash
mkdir -p ~/.local/share/MuseScore/MuseScore4/extensions
cp -r dist/extension/violin_fingerboard_highlighting ~/.local/share/MuseScore/MuseScore4/extensions/
```

macOS:

```bash
mkdir -p "$HOME/Library/Application Support/MuseScore/MuseScore4/extensions"
cp -r dist/extension/violin_fingerboard_highlighting "$HOME/Library/Application Support/MuseScore/MuseScore4/extensions/"
```

Windows (PowerShell):

```powershell
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\MuseScore\MuseScore4\extensions" | Out-Null
Copy-Item -Recurse dist/extension/violin_fingerboard_highlighting "$env:LOCALAPPDATA\MuseScore\MuseScore4\extensions"
```

For MuseScore 5.x, use `MuseScore5` instead of `MuseScore4` in the path. On
macOS the extensions folder is under `Library/Application Support`, while the
legacy plugins folder is under `Documents`.

Restart MuseScore, enable **Violin Fingerboard Highlighting** on the **Plugins** page
(**Plugins > Manage plugins...**), and launch it from
**Plugins > Composing/arranging tools**.

New plugins are disabled by default. If both packages are installed, they
appear as two entries with the same name; enable only the one for the host
version you use.

## Usage

1. Open a score.
2. Start **Violin Fingerboard Highlighting**.
3. Select a note, a chord, several notes, or a range in the score.
4. The fingerboard marks every matching string and semitone within about
   150 ms, or one best spot per pitch when **One position per note** is on.
   Selected pitches get distinct colors.
5. Use the **Range** buttons to show 12, 24, or 30 semitones.
6. Use the **−** and **+** buttons to zoom the fingerboard out or in. Zooming
   changes the semitone spacing and label size; all four strings stay visible.
7. Below the fingerboard, the **Positions** ladder shows the four finger stops
   for 1st through 7th position. The circles are numbered by finger and line up
   with the semitone columns above. The frames follow the natural notes on the
   G string, so 1st position reads A-B-C-D and each later position continues up
   the scale.
8. Use the **Options** menu to show or hide the positions ladder, note names,
   semitone ruler, grid lines, and position connectors, or to turn on the
   fingering options below. **Reset to defaults** turns every layer back on and
   clears both fingering options.
9. Turn on **One position per note** to mark a single best spot for each pitch
   instead of every match. The best spot is the one closest to the nut. With
   **Avoid open strings** enabled (the row appears while this mode is on), a
   stopped alternative is preferred when one exists.

![One position per note](docs/screenshot-single.png)

![Options](docs/screenshot-options.png)

The position ladder is a reference guide. Real fingerings depend on the key,
the string, and the musical passage.

Each row is a string, and each column is a semitone above the open string.
Position 0 is the open string. When a pitch exists in more than one place, all
of its positions are marked by default; **One position per note** narrows each
pitch to a single spot.

## How it works

The plugin uses the shared `src/shared/ui/violin_core.js` model to:

- map MIDI pitches to string/semitone positions;
- read notes, chords, and range selections from the score;
- expand a selected note to the other notes of its chord;
- deduplicate pitches and keep the MuseScore TPC spelling;
- choose the closest position for one-position-per-note mode;
- provide the reference finger stops used by the Positions ladder.

The selection is polled because MuseScore 4.7 does not reliably emit the legacy
`scoreStateChanged` signal for selection changes. The legacy adapter also
handles that signal when it does fire.

## Development

Run the core tests:

```bash
node --test tests/core.test.js
```

Rebuild the packages after changing shared files:

```bash
./tools/package.sh
```

Project layout:

```text
src/shared/ui/       shared QML view and JavaScript model
src/legacy/          legacy MuseScore plugin adapter
src/extension/       extension form and manifest
tests/               Node tests for the shared model
tools/package.sh     package builder
assets/              plugin icon
docs/                screenshots
```

The shared view can also be loaded with any Qt 6 QML runner for visual
iteration. The screenshots in this README were rendered offscreen with Qt 6.

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## Limitations

- By default every possible position is shown. **One position per note** picks
  the spot closest to the nut (optionally avoiding open strings), but this is a
  simple heuristic, not real fingering advice.
- The fingerboard is schematic: semitones have equal visual spacing, not
  physical fingerboard spacing.
- The plugin is read-only. It cannot insert or edit notes.
- Native docking is not used. In MuseScore 4.7 the panel floats, because
  legacy docking is unreliable and new extension forms do not support docking.
- Violin tuning only (G3, D4, A4, E5); viola and cello are not included.
- Transposing instruments are not converted; the violin is non-transposing.

## License

GPL-3.0-only. See [LICENSE](LICENSE).
