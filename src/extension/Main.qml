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

    // Follow the host dialog once it is visible so the view fills the
    // window when the user resizes it.
    readonly property bool hostVisible: Window.window ? Window.window.visible : false

    width: hostVisible ? Window.window.width : implicitWidth
    height: hostVisible ? Window.window.height : implicitHeight

    function refresh() {
        view.refreshFromScore(api.engraving.curScore)
    }

    FingerboardView {
        id: view

        anchors.fill: parent
        darkMode: api.theme.isDark
        // Keep the panel height steady across display-option changes. The
        // host resizes its dialog to the content's implicit size whenever
        // that changes, which would otherwise undo a user's window resize.
        resizeToContent: false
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
