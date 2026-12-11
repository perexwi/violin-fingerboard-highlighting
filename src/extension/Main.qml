// SPDX-License-Identifier: GPL-3.0-only
// MuseScore extension API adapter.

import QtQuick
import QtQuick.Window

import MuseApi.Controls
import MuseApi.Engraving
import "ui"

ExtensionBlank {
    id: root

    implicitWidth: Math.min(view.implicitWidth, Screen.desktopAvailableWidth - 64)
    implicitHeight: view.implicitHeight
    color: api.theme.backgroundPrimaryColor

    function refresh() {
        view.refreshFromScore(api.engraving.curScore)
    }

    FingerboardView {
        id: view

        anchors.fill: parent
        darkMode: api.theme.isDark
    }

    Timer {
        id: pollTimer

        interval: 150
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    onVisibleChanged: {
        if (visible) {
            refresh()
        }
    }

    Component.onCompleted: refresh()
}
