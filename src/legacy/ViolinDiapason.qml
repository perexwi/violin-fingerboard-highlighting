// SPDX-License-Identifier: GPL-3.0-only
// Legacy MuseScore 3.x/4.x plugin adapter.

import QtQuick
import QtQuick.Window

import MuseScore 3.0
import "ui"

MuseScore {
    id: plugin

    version: "0.1.0"
    title: qsTr("Violin Diapason")
    description: qsTr("Show the violin fingerboard and highlight the selected notes.")
    pluginType: "dialog"
    categoryCode: "note-input"
    thumbnailName: "violin_diapason.png"
    requiresScore: true

    width: view.implicitWidth
    height: view.implicitHeight

    readonly property bool darkMode: Window.window
                                     ? Window.window.color.hsvValue < 0.5
                                     : false

    DiapasonView {
        id: view

        anchors.fill: parent
        darkMode: plugin.darkMode
    }

    Timer {
        id: pollTimer

        interval: 150
        repeat: true
        running: plugin.visible && Qt.application.state === Qt.ApplicationActive
        triggeredOnStart: true
        onTriggered: view.refreshFromScore(plugin.curScore)
    }

    onScoreStateChanged: view.refreshFromScore(plugin.curScore)
    onRun: view.refreshFromScore(plugin.curScore)
    Component.onCompleted: view.refreshFromScore(plugin.curScore)
}
