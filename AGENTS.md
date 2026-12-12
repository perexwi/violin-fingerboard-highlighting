# AGENTS.md

MuseScore plugin that highlights violin fingerboard positions for the current
score selection. Pure QML/JavaScript — no npm package, no build toolchain beyond
the packaging script.

## Sources and build

- `src/shared/ui/` — shared `FingerboardView.qml` + `violin_core.js` model. Put
  feature logic here, not in the adapters.
- `src/legacy/` — legacy MuseScore plugin adapter (`import MuseScore 3.0`).
- `src/extension/` — extension form (`import MuseApi.*`) + `manifest.json`.
- `dist/` is generated and gitignored. Never edit or commit it; regenerate with
  `./tools/package.sh`.
- Both adapters `import "ui"`, so `package.sh` copies the shared files into
  `<package>/ui/`. If you move/rename shared files, update both `package.sh` and
  those imports.
- Package directory names deliberately differ (legacy
  `violin-fingerboard-highlighting`, extension
  `violin_fingerboard_highlighting`); don't normalize them.

## Commands

- Run all tests: `node --test tests/core.test.js` (Node 24, no deps).
- Run one test: `node --test --test-name-pattern="open-string tuning" tests/core.test.js`.
- Rebuild installable packages after touching anything under `src/`, `assets/`,
  or `LICENSE`: `./tools/package.sh`.
- `tools/package.sh` needs bash and POSIX `install` (macOS works; Windows needs
  Git Bash or WSL); it also writes `dist/releases/*.zip` when `zip` is
  available. Don't turn it into a PowerShell/cmd-specific script.
- There is no lint, typecheck, formatter, or CI config. Don't invent commands.

## Constraints

- `violin_core.js` must stay free of QML/API globals so Node can `require()` it;
  keep the CommonJS `module.exports` block at the bottom and add tests in
  `tests/core.test.js` for model changes.
- Follow the existing QML JS style (`var`, standalone `function foo()`), since
  this code is shared between QML engines and Node.
- QML component filenames must match the component name (`FingerboardView`).
  Keep 4-space indentation and the existing brace style.
- Plugin version `0.1.0` is duplicated in `src/legacy/ViolinFingerboardHighlighting.qml`
  and `src/extension/manifest.json`; bump both together and add a
  `CHANGELOG.md` entry when releasing.

## MuseScore host quirks

- Selection is polled every 150 ms because MuseScore 4.7 does not reliably emit
  legacy `scoreStateChanged`; the legacy adapter also connects that signal.
  `refreshFromScore` skips work when the pitch/TPC signature is unchanged —
  preserve that gating or the view will reset on every poll.
- `FingerboardView` overrides the host dialog's fixed min/max size hints
  (`enableWindowResizing`) and both adapters set `resizeToContent: false`.
  This is what makes the window resizable and keeps its height stable; don't
  "simplify" it without testing in MuseScore.
- The view is one shared component used by both host APIs; only adapter-level
  wiring (theme, window sizing, score access, polling) belongs in the adapters.

## Repository notes

- `README.md` covers installation paths, features, and limitations; update it
  for user-visible changes and keep `docs/*.png` screenshots current.
- `.agents/skills/` holds vendored project skills tracked via `skills-lock.json`.
  Load the `qt-qml` skill before substantial QML edits.
