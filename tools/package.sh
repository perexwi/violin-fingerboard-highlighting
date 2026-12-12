#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
#
# Build the two installable packages and release archives from the shared
# sources.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LEGACY_DIR="$ROOT/dist/legacy/violin-fingerboard-highlighting"
EXTENSION_DIR="$ROOT/dist/extension/violin_fingerboard_highlighting"
RELEASE_DIR="$ROOT/dist/releases"

VERSION="$(sed -n 's/.*"version":[[:space:]]*"\([^"]*\)".*/\1/p' \
              "$ROOT/src/extension/manifest.json" | head -n 1)"
VERSION="${VERSION:-0.0.0}"

rm -rf "$LEGACY_DIR" "$EXTENSION_DIR"
install -d "$LEGACY_DIR/ui" "$EXTENSION_DIR/ui"

install -m 644 "$ROOT/src/shared/ui/FingerboardView.qml" "$LEGACY_DIR/ui/FingerboardView.qml"
install -m 644 "$ROOT/src/shared/ui/violin_core.js" "$LEGACY_DIR/ui/violin_core.js"
install -m 644 "$ROOT/src/legacy/ViolinFingerboardHighlighting.qml" "$LEGACY_DIR/ViolinFingerboardHighlighting.qml"
install -m 644 "$ROOT/assets/violin_fingerboard_highlighting.png" "$LEGACY_DIR/violin_fingerboard_highlighting.png"
install -m 644 "$ROOT/LICENSE" "$LEGACY_DIR/LICENSE"

install -m 644 "$ROOT/src/shared/ui/FingerboardView.qml" "$EXTENSION_DIR/ui/FingerboardView.qml"
install -m 644 "$ROOT/src/shared/ui/violin_core.js" "$EXTENSION_DIR/ui/violin_core.js"
install -m 644 "$ROOT/src/extension/Main.qml" "$EXTENSION_DIR/Main.qml"
install -m 644 "$ROOT/src/extension/manifest.json" "$EXTENSION_DIR/manifest.json"
install -m 644 "$ROOT/assets/violin_fingerboard_highlighting.png" "$EXTENSION_DIR/violin_fingerboard_highlighting.png"
install -m 644 "$ROOT/LICENSE" "$EXTENSION_DIR/LICENSE"

rm -rf "$RELEASE_DIR"
if command -v zip >/dev/null 2>&1; then
    install -d "$RELEASE_DIR"
    (cd "$ROOT/dist/legacy" \
        && zip -qr "$RELEASE_DIR/violin-fingerboard-highlighting-$VERSION.zip" \
                   violin-fingerboard-highlighting)
    (cd "$ROOT/dist/extension" \
        && zip -qr "$RELEASE_DIR/violin_fingerboard_highlighting-$VERSION.zip" \
                   violin_fingerboard_highlighting)
fi

printf 'Built:\n  %s\n  %s\n' "$LEGACY_DIR" "$EXTENSION_DIR"
if command -v zip >/dev/null 2>&1; then
    printf '\nRelease archives:\n  %s\n  %s\n' \
        "$RELEASE_DIR/violin-fingerboard-highlighting-$VERSION.zip" \
        "$RELEASE_DIR/violin_fingerboard_highlighting-$VERSION.zip"
else
    printf '\nzip not found; release archives were not built.\n'
fi
printf '\nLegacy install example:\n  cp -r %s ~/Documents/MuseScore4/Plugins/\n' "$LEGACY_DIR"
printf '\nExtension install example (MuseScore 4.7):\n'
printf '  mkdir -p ~/.local/share/MuseScore/MuseScore4/extensions\n'
printf '  cp -r %s ~/.local/share/MuseScore/MuseScore4/extensions/\n' "$EXTENSION_DIR"
