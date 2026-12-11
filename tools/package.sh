#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
#
# Build the two installable packages from the shared sources.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LEGACY_DIR="$ROOT/dist/legacy/violin_fingering"
EXTENSION_DIR="$ROOT/dist/extension/violin_diapason"

rm -rf "$LEGACY_DIR" "$EXTENSION_DIR"
install -d "$LEGACY_DIR/ui" "$EXTENSION_DIR/ui"

install -m 644 "$ROOT/src/shared/ui/DiapasonView.qml" "$LEGACY_DIR/ui/DiapasonView.qml"
install -m 644 "$ROOT/src/shared/ui/violin_core.js" "$LEGACY_DIR/ui/violin_core.js"
install -m 644 "$ROOT/src/legacy/ViolinDiapason.qml" "$LEGACY_DIR/ViolinDiapason.qml"
install -m 644 "$ROOT/assets/violin_diapason.png" "$LEGACY_DIR/violin_diapason.png"
install -m 644 "$ROOT/LICENSE" "$LEGACY_DIR/LICENSE"

install -m 644 "$ROOT/src/shared/ui/DiapasonView.qml" "$EXTENSION_DIR/ui/DiapasonView.qml"
install -m 644 "$ROOT/src/shared/ui/violin_core.js" "$EXTENSION_DIR/ui/violin_core.js"
install -m 644 "$ROOT/src/extension/Main.qml" "$EXTENSION_DIR/Main.qml"
install -m 644 "$ROOT/src/extension/manifest.json" "$EXTENSION_DIR/manifest.json"
install -m 644 "$ROOT/assets/violin_diapason.png" "$EXTENSION_DIR/violin_diapason.png"
install -m 644 "$ROOT/LICENSE" "$EXTENSION_DIR/LICENSE"

printf 'Built:\n  %s\n  %s\n' "$LEGACY_DIR" "$EXTENSION_DIR"
printf '\nLegacy install example:\n  cp -r %s ~/Documents/MuseScore4/Plugins/\n' "$LEGACY_DIR"
printf '\nExtension install example (MuseScore 4.7):\n'
printf '  mkdir -p ~/.local/share/MuseScore/MuseScore4/extensions\n'
printf '  cp -r %s ~/.local/share/MuseScore/MuseScore4/extensions/\n' "$EXTENSION_DIR"
