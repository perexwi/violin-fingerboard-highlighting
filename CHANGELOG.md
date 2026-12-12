# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-12

### Added

- Fingerboard view for violin tuning G3, D4, A4, E5, with one cell per
  semitone, a visible nut, and string labels.
- Highlighting for selected notes, chords, multiple notes, and range
  selections, preserving MuseScore's enharmonic spelling.
- A distinct color per selected pitch for the highlighted positions.
- Range selector for 12, 24, or 30 semitones, plus zoom controls.
- Reference positions ladder for 1st through 7th position.
- Options menu with display toggles, a one-position-per-note mode, and an
  avoid-open-strings preference for that mode.
- Resizable window with horizontal scrolling and light/dark themes.
- Legacy plugin and extension packages for MuseScore 4.7.x, built by
  `tools/package.sh`.
- Node tests for the shared fingerboard model.

[Unreleased]: https://github.com/perexwi/violin-fingerboard-highlighting/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/perexwi/violin-fingerboard-highlighting/releases/tag/v0.1.0
