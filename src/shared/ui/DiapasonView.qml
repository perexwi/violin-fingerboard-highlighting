// SPDX-License-Identifier: GPL-3.0-only
// Shared violin diapason view for the legacy plugin and extension form.

import QtQuick
import "violin_core.js" as Core

Rectangle {
    id: root

    implicitWidth: 990
    implicitHeight: 322

    property int maxSemitone: 30
    property var selectedNotes: []
    property bool darkMode: false
    property string lastSignature: ""

    readonly property var board: Core.buildBoard(maxSemitone)
    readonly property var selectedMap: Core.selectedLabelMap(selectedNotes, maxSemitone)
    readonly property var unmappedNotes: Core.notesWithoutPositions(selectedNotes, maxSemitone)
    readonly property bool hasSelection: selectedNotes.length > 0
    readonly property int selectedCount: selectedNotes.length
    readonly property int highlightedCount: Object.keys(selectedMap).length
    readonly property string selectedSummary: Core.selectionLabels(selectedNotes, 8)
    readonly property string tuningText: qsTr("Tuning: G3 · D4 · A4 · E5")
    readonly property var rangeOptions: [12, 24, 30]

    readonly property string rangeStatus: {
        if (unmappedNotes.length === 0) {
            return ""
        }
        if (unmappedNotes.length === 1) {
            return qsTr("1 note is outside this range")
        }
        return qsTr("%1 notes are outside this range").arg(unmappedNotes.length)
    }

    readonly property string summaryText: {
        if (!hasSelection) {
            return qsTr("Select notes in the score to mark every possible position.")
        }
        var text = qsTr("Selected: %1").arg(selectedSummary)
        if (rangeStatus !== "") {
            text += "  ·  " + rangeStatus
        }
        return text
    }

    readonly property string footerText: {
        if (!hasSelection) {
            return qsTr("Every semitone from the open string (0) to the selected range is shown.")
        }
        var noteWord = selectedCount === 1 ? qsTr("note") : qsTr("notes")
        var positionWord = highlightedCount === 1 ? qsTr("position") : qsTr("positions")
        return qsTr("%1 %2 selected · %3 %4 highlighted")
                .arg(selectedCount).arg(noteWord)
                .arg(highlightedCount).arg(positionWord)
    }

    readonly property int cellWidth: 28
    readonly property int rowHeight: 32
    readonly property int headerRowHeight: 22
    readonly property int labelWidth: 54
    readonly property int nutWidth: 8
    readonly property int boardGap: 8
    readonly property int cardPadding: 12
    readonly property int boardWidth: nutWidth + (maxSemitone + 1) * cellWidth
    readonly property int boardHeight: headerRowHeight + 4 * rowHeight

    readonly property color backgroundColor: darkMode ? "#1b1b1d" : "#f4f1ec"
    readonly property color panelColor: darkMode ? "#242426" : "#ffffff"
    readonly property color dividerColor: darkMode ? "#3a3a3d" : "#ded8cf"
    readonly property color textColor: darkMode ? "#f3efe8" : "#26221d"
    readonly property color mutedColor: darkMode ? "#a8a29a" : "#6f685f"
    readonly property color accentColor: darkMode ? "#f0b64b" : "#a64b14"
    readonly property color accentTextColor: darkMode ? "#241a0c" : "#ffffff"
    readonly property color rangeHoverColor: darkMode ? "#323236" : "#f1e9dd"
    readonly property color boardColor: darkMode ? "#151312" : "#3a3029"
    readonly property color boardBorderColor: darkMode ? "#2e2a27" : "#4a3d33"
    readonly property color boardTextColor: "#f4ead9"
    readonly property color boardMutedColor: Qt.rgba(0.96, 0.90, 0.81, 0.55)
    readonly property color boardFaintColor: Qt.rgba(0.96, 0.90, 0.81, 0.30)
    readonly property color stringLineColor: Qt.rgba(0.85, 0.78, 0.68, 0.55)
    readonly property color gridColor: Qt.rgba(1.0, 1.0, 1.0, 0.07)
    readonly property color nutColor: darkMode ? "#d8cbb8" : "#e8dcc8"

    color: backgroundColor

    function refreshFromScore(score) {
        var result = Core.collectSelectedNotes(score)
        if (result.signature === lastSignature) {
            return
        }
        lastSignature = result.signature
        selectedNotes = result.notes
    }

    Rectangle {
        id: headerCard

        x: 14
        y: 14
        width: root.width - 28
        height: 86
        radius: 10
        color: root.panelColor
        border.width: 1
        border.color: root.dividerColor

        Item {
            anchors.fill: parent
            anchors.margins: 12

            Text {
                id: titleText

                anchors.left: parent.left
                anchors.right: rangeRow.left
                anchors.rightMargin: 16
                anchors.top: parent.top
                text: qsTr("Violin Diapason")
                color: root.textColor
                font.pixelSize: 17
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                id: tuningText

                anchors.left: parent.left
                anchors.right: titleText.right
                anchors.top: titleText.bottom
                anchors.topMargin: 1
                text: root.tuningText
                color: root.mutedColor
                font.pixelSize: 11
                elide: Text.ElideRight
            }

            Text {
                id: summaryText

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: tuningText.bottom
                anchors.topMargin: 7
                text: root.summaryText
                color: root.hasSelection ? root.textColor : root.mutedColor
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            Row {
                id: rangeRow

                anchors.top: parent.top
                anchors.right: parent.right
                spacing: 4

                Item {
                    width: rangeLabel.implicitWidth
                    height: 24

                    Text {
                        id: rangeLabel

                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Range")
                        color: root.mutedColor
                        font.pixelSize: 11
                    }
                }

                Repeater {
                    model: root.rangeOptions

                    delegate: Rectangle {
                        id: rangeButton

                        width: 38
                        height: 24
                        radius: 12
                        readonly property bool selected: root.maxSemitone === modelData
                        color: selected ? root.accentColor
                                        : (rangeMouse.containsMouse
                                           ? root.rangeHoverColor : "transparent")
                        border.width: activeFocus ? 2 : 1
                        border.color: selected ? root.accentColor : root.dividerColor
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Show %1 semitones").arg(modelData)

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: rangeButton.selected ? root.accentTextColor : root.textColor
                            font.pixelSize: 11
                            font.bold: rangeButton.selected
                        }

                        MouseArea {
                            id: rangeMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                rangeButton.forceActiveFocus()
                                root.maxSemitone = modelData
                            }
                        }

                        Keys.onSpacePressed: root.maxSemitone = modelData
                        Keys.onReturnPressed: root.maxSemitone = modelData
                    }
                }
            }
        }
    }

    Rectangle {
        id: boardCard

        x: 14
        y: headerCard.y + headerCard.height + 10
        width: root.width - 28
        height: root.cardPadding * 2 + root.boardHeight
        radius: 10
        color: root.boardColor
        border.width: 1
        border.color: root.boardBorderColor

        Item {
            id: boardInner

            anchors.fill: parent
            anchors.margins: root.cardPadding

            Column {
                id: stringLabels

                width: root.labelWidth

                Item {
                    width: 1
                    height: root.headerRowHeight
                }

                Repeater {
                    model: root.board

                    delegate: Item {
                        property var rowData: modelData

                        width: stringLabels.width
                        height: root.rowHeight

                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: rowData.label
                            color: root.boardTextColor
                            font.pixelSize: 12
                            font.bold: true
                        }
                    }
                }
            }

            Flickable {
                id: boardFlick

                anchors.left: stringLabels.right
                anchors.leftMargin: root.boardGap
                anchors.right: parent.right
                anchors.top: parent.top
                height: parent.height
                contentWidth: boardColumn.width
                contentHeight: boardColumn.height
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: boardColumn

                    width: root.boardWidth

                    Row {
                        width: boardColumn.width
                        height: root.headerRowHeight

                        Item {
                            width: root.nutWidth
                            height: 1
                        }

                        Repeater {
                            model: root.maxSemitone + 1

                            delegate: Text {
                                width: root.cellWidth
                                height: root.headerRowHeight
                                text: modelData
                                color: root.boardFaintColor
                                font.pixelSize: 8
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Repeater {
                        model: root.board

                        delegate: Item {
                            id: boardRow

                            property var rowData: modelData

                            width: boardColumn.width
                            height: root.rowHeight

                            Rectangle {
                                x: root.nutWidth
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - root.nutWidth
                                height: 1
                                color: root.stringLineColor
                            }

                            Row {
                                x: root.nutWidth

                                Repeater {
                                    model: boardRow.rowData.cells

                                    delegate: Item {
                                        id: boardCell

                                        property var cellData: modelData
                                        readonly property string markLabel: {
                                            var key = cellData.string + ":" + cellData.semitone
                                            return root.selectedMap[key] || ""
                                        }

                                        width: root.cellWidth
                                        height: root.rowHeight

                                        Rectangle {
                                            width: 1
                                            height: parent.height
                                            color: root.gridColor
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            text: boardCell.cellData.name
                                            color: root.boardMutedColor
                                            font.pixelSize: 9
                                            visible: boardCell.markLabel === ""
                                        }

                                        Rectangle {
                                            id: selectionPill

                                            anchors.centerIn: parent
                                            width: Math.min(parent.width - 4,
                                                            pillLabel.implicitWidth + 8)
                                            height: 19
                                            radius: 9.5
                                            color: root.accentColor
                                            visible: boardCell.markLabel !== ""

                                            Text {
                                                id: pillLabel

                                                anchors.centerIn: parent
                                                width: parent.width - 4
                                                text: boardCell.markLabel
                                                color: root.accentTextColor
                                                font.pixelSize: 9
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        x: 0
                        y: root.headerRowHeight
                        width: root.nutWidth
                        height: 4 * root.rowHeight
                        radius: 2
                        color: root.nutColor
                    }
                }
            }
        }
    }

    Text {
        id: footerLabel

        x: 14
        y: boardCard.y + boardCard.height + 8
        width: root.width - 28
        height: 16
        text: root.footerText
        color: root.mutedColor
        font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
