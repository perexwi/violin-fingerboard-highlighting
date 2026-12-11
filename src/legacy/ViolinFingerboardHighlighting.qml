// SPDX-License-Identifier: GPL-3.0-only
// Legacy MuseScore 3.x/4.x plugin adapter.

import QtQuick
import QtQuick.Window

import MuseScore 3.0
import "ui"

MuseScore {
    id: plugin

    version: "0.1.0"
    title: qsTr("Violin Fingerboard Highlighting")
    description: qsTr("Show the violin fingerboard and highlight the selected notes.")
    pluginType: "dialog"
    categoryCode: "composing-arranging-tools"
    thumbnailName: "violin_fingerboard_highlighting.png"
    requiresScore: true

    // Follow the host dialog once it is visible so the view fills the
    // window when the user resizes it. Before that, use the content size
    // to let MuseScore size the dialog.
    readonly property bool hostVisible: Window.window ? Window.window.visible : false

    width: hostVisible
           ? Window.window.width
           : Math.min(view.implicitWidth, Screen.desktopAvailableWidth - 64)
    height: hostVisible ? Window.window.height : view.implicitHeight

    // The window background can be transparent for hosted dialogs, so prefer
    // the theme-colored viewer rectangle around the plugin.
    readonly property bool darkMode: plugin.detectDarkMode()

    function detectDarkMode()
    {
        var item = plugin.parent
        for (var depth = 0; item && depth < 8; depth++) {
            if (item.color !== undefined && item.color.a > 0) {
                return item.color.hsvValue < 0.5
            }
            item = item.parent
        }

        if (Window.window && Window.window.color.a > 0) {
            return Window.window.color.hsvValue < 0.5
        }

        return false
    }

    FingerboardView {
        id: view

        anchors.fill: parent
        darkMode: plugin.darkMode
        // MuseScore does not resize a legacy dialog after it is created, so
        // keep the panel height steady and leave a placeholder in the gap.
        resizeToContent: false
    }

    Timer {
        id: pollTimer

        interval: 150
        repeat: true
        running: plugin.visible
        triggeredOnStart: true
        onTriggered: view.refreshFromScore(plugin.curScore)
    }

    onScoreStateChanged: view.refreshFromScore(plugin.curScore)
    onRun: view.refreshFromScore(plugin.curScore)
    Component.onCompleted: view.refreshFromScore(plugin.curScore)
}
