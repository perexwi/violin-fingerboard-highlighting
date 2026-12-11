// SPDX-License-Identifier: GPL-3.0-only
// MuseScore extension API adapter.

import QtQuick

import MuseApi.Controls
import MuseApi.Engraving
import "ui"

ExtensionBlank {
    id: root

    implicitWidth: view.implicitWidth
    implicitHeight: view.implicitHeight
    color: api.theme.backgroundPrimaryColor

    function refresh() {
        view.refreshFromScore(api.engraving.curScore)
    }

    DiapasonView {
        id: view

        anchors.fill: parent
        darkMode: api.theme.isDark
    }

    Timer {
        id: pollTimer

        interval: 150
        repeat: true
        running: root.visible && Qt.application.state === Qt.ApplicationActive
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
