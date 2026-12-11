// SPDX-License-Identifier: GPL-3.0-only
// Shared violin diapason view for the legacy plugin and extension form.

import QtQuick
import "violin_core.js" as Core

Rectangle {
    id: root

    property int maxSemitone: 30
    property var selectedNotes: []
    property bool darkMode: false
    property string lastSignature: ""
    property real zoom: 1.0

    readonly property real minZoom: 0.75
    readonly property real maxZoom: 2.0
    readonly property real zoomStep: 0.25
    readonly property string zoomLabel: Math.round(zoom * 100) + "%"

    readonly property var board: Core.buildBoard(maxSemitone)
    readonly property var selectedMap: Core.selectedCellMap(selectedNotes, maxSemitone)
    readonly property var unmappedNotes: Core.notesWithoutPositions(selectedNotes, maxSemitone)
    readonly property bool hasSelection: selectedNotes.length > 0
    readonly property int selectedCount: selectedNotes.length
    readonly property int highlightedCount: Object.keys(selectedMap).length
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

    readonly property string summaryMarkup: {
        if (!hasSelection) {
            return ""
        }
        var parts = []
        var count = Math.min(selectedNotes.length, 8)
        for (var index = 0; index < count; index++) {
            parts.push("<font color=\"" + noteColor(index) + "\"><b>"
                       + escapeHtml(selectedNotes[index].label) + "</b></font>")
        }
        var text = parts.join(", ")
        if (count < selectedNotes.length) {
            text += " …"
        }
        return text
    }

    readonly property string summaryText: {
        if (!hasSelection) {
            return qsTr("Select notes in the score to mark every possible position.")
        }
        var text = qsTr("Selected: ") + summaryMarkup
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

    readonly property int cellWidth: Math.round(28 * zoom)
    readonly property int rowHeight: 32
    readonly property int headerRowHeight: 22
    readonly property int labelWidth: Math.round(64 * zoom)
    readonly property int nutWidth: Math.max(6, Math.round(8 * zoom))
    readonly property int boardGap: 8
    readonly property int cardPadding: 12
    readonly property int boardWidth: nutWidth + (maxSemitone + 1) * cellWidth
    readonly property int boardHeight: headerRowHeight + 4 * rowHeight

    readonly property var positionRows: Core.buildPositions()
    readonly property int positionRowHeight: 24
    readonly property int positionHeaderHeight: 16
    readonly property int positionGap: 8
    readonly property int positionAreaHeight:
        positionGap + positionHeaderHeight
        + positionRows.length * positionRowHeight

    readonly property int cellFontSize: Math.max(7, Math.round(9 * zoom))
    readonly property int guideFontSize: Math.max(7, Math.round(8 * zoom))
    readonly property int stringFontSize: Math.max(9, Math.round(12 * zoom))
    readonly property int pillHeight: Math.min(rowHeight - 6,
                                               Math.max(14, Math.round(19 * zoom)))
    readonly property int positionDotSize:
        Math.max(10, Math.min(20, Math.round(14 * zoom)))
    readonly property int positionDotFontSize:
        Math.max(7, Math.round(positionDotSize * 0.55))
    readonly property int positionLabelFontSize: Math.max(7, Math.round(8 * zoom))
    readonly property int positionHeaderFontSize: Math.max(7, Math.round(8 * zoom))
    readonly property int positionLineHeight: Math.max(1, Math.round(1.5 * zoom))

    implicitWidth: 990
    implicitHeight: 14 + 86 + 10 + cardPadding * 2 + boardHeight
                    + positionAreaHeight + 8 + 16 + 14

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
    readonly property color stringLineColor: Qt.rgba(0.85, 0.78, 0.68, 0.10)
    readonly property color gridColor: Qt.rgba(1.0, 1.0, 1.0, 0.07)
    readonly property color nutColor: darkMode ? "#d8cbb8" : "#e8dcc8"

    readonly property var noteColors: darkMode
        ? ["#f0b64b", "#67c9e8", "#c79bf2", "#7ed957",
           "#ff8a7a", "#ffd166", "#8ab4f8", "#f48fb1"]
        : ["#a64b14", "#1f6f8b", "#7a3e9d", "#2e7d32",
           "#b3261e", "#8a6d00", "#005a9c", "#9c1c6b"]

    color: backgroundColor

    function noteColor(index)
    {
        var colors = noteColors
        if (!colors || colors.length === 0) {
            return accentColor
        }
        return colors[((index % colors.length) + colors.length) % colors.length]
    }

    function noteTextColor(index)
    {
        return darkMode ? "#241a0c" : "#ffffff"
    }

    function escapeHtml(value)
    {
        return String(value === undefined ? "" : value)
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
    }

    function zoomIn()
    {
        zoom = Math.min(maxZoom, Math.round((zoom + zoomStep) * 100) / 100)
    }

    function zoomOut()
    {
        zoom = Math.max(minZoom, Math.round((zoom - zoomStep) * 100) / 100)
    }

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
                anchors.right: zoomRow.left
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
                textFormat: Text.StyledText
                color: root.hasSelection ? root.textColor : root.mutedColor
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            Row {
                id: zoomRow

                anchors.top: parent.top
                anchors.right: rangeRow.left
                anchors.rightMargin: 12
                spacing: 4

                Rectangle {
                    id: zoomOutButton

                    width: 24
                    height: 24
                    radius: 12
                    readonly property bool canZoom: root.zoom > root.minZoom
                    color: zoomOutMouse.containsMouse && canZoom
                           ? root.rangeHoverColor : "transparent"
                    border.width: 1
                    border.color: root.dividerColor
                    opacity: canZoom ? 1 : 0.35
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Zoom out")

                    Text {
                        anchors.centerIn: parent
                        text: "−"
                        color: root.textColor
                        font.pixelSize: 15
                        font.bold: true
                    }

                    MouseArea {
                        id: zoomOutMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: zoomOutButton.canZoom
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.zoomOut()
                    }

                    Keys.onSpacePressed: if (zoomOutButton.canZoom) root.zoomOut()
                    Keys.onReturnPressed: if (zoomOutButton.canZoom) root.zoomOut()
                }

                Item {
                    width: 42
                    height: 24

                    Text {
                        anchors.centerIn: parent
                        text: root.zoomLabel
                        color: root.mutedColor
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    id: zoomInButton

                    width: 24
                    height: 24
                    radius: 12
                    readonly property bool canZoom: root.zoom < root.maxZoom
                    color: zoomInMouse.containsMouse && canZoom
                           ? root.rangeHoverColor : "transparent"
                    border.width: 1
                    border.color: root.dividerColor
                    opacity: canZoom ? 1 : 0.35
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Zoom in")

                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        color: root.textColor
                        font.pixelSize: 15
                        font.bold: true
                    }

                    MouseArea {
                        id: zoomInMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: zoomInButton.canZoom
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.zoomIn()
                    }

                    Keys.onSpacePressed: if (zoomInButton.canZoom) root.zoomIn()
                    Keys.onReturnPressed: if (zoomInButton.canZoom) root.zoomIn()
                }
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
        height: root.cardPadding * 2 + root.boardHeight + root.positionAreaHeight
        radius: 10
        color: root.boardColor
        border.width: 1
        border.color: root.boardBorderColor

        Item {
            id: boardInner

            anchors.fill: parent
            anchors.margins: root.cardPadding
            clip: true

            Rectangle {
                y: root.boardHeight + root.positionGap / 2
                width: parent.width
                height: 1
                color: root.boardBorderColor
            }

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
                            font.pixelSize: root.stringFontSize
                            font.bold: true
                        }
                    }
                }

                Item {
                    width: 1
                    height: root.positionGap
                }

                Item {
                    width: stringLabels.width
                    height: root.positionHeaderHeight

                    Text {
                        width: parent.width
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Positions")
                        color: root.boardMutedColor
                        font.pixelSize: root.positionHeaderFontSize
                        font.bold: true
                    }
                }

                Repeater {
                    model: root.positionRows

                    delegate: Item {
                        property var positionData: modelData

                        width: stringLabels.width
                        height: root.positionRowHeight

                        Text {
                            width: parent.width
                            anchors.verticalCenter: parent.verticalCenter
                            text: positionData.label
                            color: positionData.fingers[0] <= root.maxSemitone
                                   ? root.boardTextColor : root.boardFaintColor
                            font.pixelSize: root.positionLabelFontSize
                            font.bold: true
                            elide: Text.ElideRight
                            Accessible.role: Accessible.StaticText
                            Accessible.name: positionData.label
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
                                font.pixelSize: root.guideFontSize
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
                                        readonly property var markData: {
                                            var key = cellData.string + ":" + cellData.semitone
                                            return root.selectedMap[key] || null
                                        }
                                        readonly property string markLabel: markData
                                                                             ? markData.label
                                                                             : ""
                                        readonly property int markOrder: markData
                                                                         ? markData.order
                                                                         : -1
                                        readonly property color markColor:
                                            root.noteColor(Math.max(0, markOrder))
                                        readonly property color markTextColor:
                                            root.noteTextColor(Math.max(0, markOrder))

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
                                            font.pixelSize: root.cellFontSize
                                            visible: boardCell.markLabel === ""
                                        }

                                        Rectangle {
                                            id: selectionPill

                                            anchors.centerIn: parent
                                            width: Math.min(parent.width - 4,
                                                            pillLabel.implicitWidth
                                                            + Math.round(8 * root.zoom))
                                            height: root.pillHeight
                                            radius: height / 2
                                            color: boardCell.markColor
                                            visible: boardCell.markLabel !== ""

                                            Text {
                                                id: pillLabel

                                                anchors.centerIn: parent
                                                width: parent.width - 4
                                                text: boardCell.markLabel
                                                color: boardCell.markTextColor
                                                font.pixelSize: root.cellFontSize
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

                    Item {
                        width: 1
                        height: root.positionGap
                    }

                    Item {
                        width: 1
                        height: root.positionHeaderHeight
                    }

                    Repeater {
                        model: root.positionRows

                        delegate: Item {
                            id: positionRow

                            property var positionData: modelData
                            readonly property var visibleFingers: {
                                var result = []
                                for (var fingerIndex = 0;
                                     fingerIndex < positionData.fingers.length;
                                     fingerIndex++) {
                                    if (positionData.fingers[fingerIndex] <= root.maxSemitone) {
                                        result.push(positionData.fingers[fingerIndex])
                                    }
                                }
                                return result
                            }
                            readonly property real firstCenter:
                                visibleFingers.length > 0
                                ? root.nutWidth
                                  + (visibleFingers[0] + 0.5) * root.cellWidth
                                : 0
                            readonly property real lastCenter:
                                visibleFingers.length > 0
                                ? root.nutWidth
                                  + (visibleFingers[visibleFingers.length - 1]
                                     + 0.5) * root.cellWidth
                                : 0

                            width: boardColumn.width
                            height: root.positionRowHeight
                            opacity: positionData.fingers[0] <= root.maxSemitone ? 1 : 0.35

                            Rectangle {
                                visible: positionRow.visibleFingers.length > 1
                                x: positionRow.firstCenter
                                y: (parent.height - height) / 2
                                width: Math.max(0, positionRow.lastCenter - positionRow.firstCenter)
                                height: root.positionLineHeight
                                radius: height / 2
                                color: root.boardMutedColor
                            }

                            Repeater {
                                model: positionRow.visibleFingers

                                delegate: Rectangle {
                                    x: root.nutWidth + (modelData + 0.5) * root.cellWidth - width / 2
                                    y: (parent.height - height) / 2
                                    width: root.positionDotSize
                                    height: width
                                    radius: width / 2
                                    color: root.nutColor
                                    border.width: 1
                                    border.color: root.boardBorderColor

                                    Text {
                                        anchors.centerIn: parent
                                        text: index + 1
                                        color: root.boardColor
                                        font.pixelSize: root.positionDotFontSize
                                        font.bold: true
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
