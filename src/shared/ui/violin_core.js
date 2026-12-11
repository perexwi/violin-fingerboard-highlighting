// Violin fingerboard core model.
// Shared by the legacy plugin and the extension form.
// This file must stay free of QML/API globals so it can also run under Node.

var STRINGS = [
    { name: "E", openPitch: 76, label: "E5" },
    { name: "A", openPitch: 69, label: "A4" },
    { name: "D", openPitch: 62, label: "D4" },
    { name: "G", openPitch: 55, label: "G3" }
];

var DEFAULT_MAX_SEMITONE = 30;

var SHARP_NAMES = [
    "C", "C♯", "D", "D♯", "E", "F",
    "F♯", "G", "G♯", "A", "A♯", "B"
];

var FLAT_NAMES = [
    "C", "D♭", "D", "E♭", "E", "F",
    "G♭", "G", "A♭", "A", "B♭", "B"
];

// MuseScore tonal pitch classes. Index 0 is tpc -1.
var TPC_NAMES = [
    "F♭♭", "C♭♭", "G♭♭", "D♭♭", "A♭♭", "E♭♭", "B♭♭",
    "F♭", "C♭", "G♭", "D♭", "A♭", "E♭", "B♭",
    "F", "C", "G", "D", "A", "E", "B",
    "F♯", "C♯", "G♯", "D♯", "A♯", "E♯", "B♯",
    "F♯♯", "C♯♯", "G♯♯", "D♯♯", "A♯♯", "E♯♯", "B♯♯"
];

function pitchClass(pitch)
{
    return ((pitch % 12) + 12) % 12;
}

function octaveOf(pitch)
{
    return Math.floor(pitch / 12) - 1;
}

function noteName(pitch, useFlats)
{
    var names = useFlats ? FLAT_NAMES : SHARP_NAMES;
    return names[pitchClass(pitch)] + octaveOf(pitch);
}

function tpcToName(tpc)
{
    if (typeof tpc !== "number" || tpc < -1 || tpc > 33) {
        return "";
    }
    return TPC_NAMES[tpc + 1];
}

function pitchName(pitch, tpc)
{
    var name = tpcToName(tpc);
    if (name === "") {
        name = SHARP_NAMES[pitchClass(pitch)];
    }
    return name + octaveOf(pitch);
}

function cellName(pitch)
{
    return SHARP_NAMES[pitchClass(pitch)];
}

function positionsForPitch(pitch, maxSemitone)
{
    var limit = typeof maxSemitone === "number" ? maxSemitone : DEFAULT_MAX_SEMITONE;
    var result = [];
    for (var stringIndex = 0; stringIndex < STRINGS.length; stringIndex++) {
        var openPitch = STRINGS[stringIndex].openPitch;
        for (var semitone = 0; semitone <= limit; semitone++) {
            if (openPitch + semitone === pitch) {
                result.push({ string: stringIndex, semitone: semitone });
            }
        }
    }
    return result;
}

function buildBoard(maxSemitone)
{
    var limit = typeof maxSemitone === "number" ? maxSemitone : DEFAULT_MAX_SEMITONE;
    var rows = [];
    for (var stringIndex = 0; stringIndex < STRINGS.length; stringIndex++) {
        var stringData = STRINGS[stringIndex];
        var cells = [];
        for (var semitone = 0; semitone <= limit; semitone++) {
            var pitch = stringData.openPitch + semitone;
            cells.push({
                string: stringIndex,
                semitone: semitone,
                pitch: pitch,
                name: cellName(pitch),
                pitchClass: pitchClass(pitch),
                octave: octaveOf(pitch)
            });
        }
        rows.push({
            string: stringIndex,
            name: stringData.name,
            label: stringData.label,
            cells: cells
        });
    }
    return rows;
}

// Reference finger stops for positions 1-7, in semitones above the open
// string. The offsets follow the natural notes of the G string, so each
// position reads A-B-C-D, B-C-D-E, C-D-E-F and so on. The same hand frame
// applies to every string, producing the usual sharp spellings elsewhere.
var POSITION_FINGERS = [
    [2, 4, 5, 7],
    [4, 5, 7, 9],
    [5, 7, 9, 10],
    [7, 9, 10, 12],
    [9, 10, 12, 14],
    [10, 12, 14, 16],
    [12, 14, 16, 17]
];

function ordinal(number)
{
    var rest = number % 100;
    if (rest >= 11 && rest <= 13) {
        return number + "th";
    }
    switch (number % 10) {
    case 1:
        return number + "st";
    case 2:
        return number + "nd";
    case 3:
        return number + "rd";
    default:
        return number + "th";
    }
}

function buildPositions()
{
    var result = [];
    for (var index = 0; index < POSITION_FINGERS.length; index++) {
        result.push({
            number: index + 1,
            label: ordinal(index + 1) + " position",
            fingers: POSITION_FINGERS[index].slice()
        });
    }
    return result;
}

function bestPositionForPitch(pitch, maxSemitone, avoidOpenStrings)
{
    var positions = positionsForPitch(pitch, maxSemitone);
    if (positions.length === 0) {
        return null;
    }

    var best = null;
    var stopped = null;
    for (var index = 0; index < positions.length; index++) {
        var candidate = positions[index];
        if (best === null || candidate.semitone < best.semitone) {
            best = candidate;
        }
        if (candidate.semitone > 0
                && (stopped === null || candidate.semitone < stopped.semitone)) {
            stopped = candidate;
        }
    }

    return avoidOpenStrings && stopped !== null ? stopped : best;
}

function isNote(element)
{
    return !!element && typeof element.pitch === "number";
}

function isChord(element)
{
    return !!element && !isNote(element) && element.notes &&
           typeof element.notes.length === "number";
}

function addNote(note, noteMap)
{
    if (!isNote(note)) {
        return;
    }

    var key = String(note.pitch);
    if (noteMap[key]) {
        return;
    }

    noteMap[key] = {
        pitch: note.pitch,
        tpc: typeof note.tpc === "number" ? note.tpc : undefined,
        label: pitchName(note.pitch, note.tpc)
    };
}

function addNoteAndChordSiblings(note, noteMap)
{
    addNote(note, noteMap);

    var parent = note ? note.parent : null;
    if (parent && parent.notes && typeof parent.notes.length === "number") {
        for (var index = 0; index < parent.notes.length; index++) {
            addNote(parent.notes[index], noteMap);
        }
    }
}

function collectSelectedNotes(score)
{
    var result = { notes: [], pitches: [], signature: "" };

    if (!score) {
        return result;
    }

    var selection = null;
    try {
        selection = score.selection;
    } catch (error) {
        return result;
    }

    if (!selection) {
        return result;
    }

    var elements = null;
    try {
        elements = selection.elements;
    } catch (error) {
        return result;
    }

    if (!elements) {
        return result;
    }

    var noteMap = {};
    for (var index = 0; index < elements.length; index++) {
        var element = elements[index];
        if (isNote(element)) {
            addNoteAndChordSiblings(element, noteMap);
        } else if (isChord(element)) {
            for (var noteIndex = 0; noteIndex < element.notes.length; noteIndex++) {
                addNote(element.notes[noteIndex], noteMap);
            }
        }
    }

    var pitchKeys = Object.keys(noteMap);
    var pitches = [];
    for (var keyIndex = 0; keyIndex < pitchKeys.length; keyIndex++) {
        pitches.push(Number(pitchKeys[keyIndex]));
    }
    pitches.sort(function(a, b) { return a - b; });

    for (var pitchIndex = 0; pitchIndex < pitches.length; pitchIndex++) {
        var note = noteMap[String(pitches[pitchIndex])];
        result.notes.push(note);
        result.pitches.push(note.pitch);
    }

    result.signature = selectionSignature(result.notes);
    return result;
}

function selectionSignature(notes)
{
    var parts = [];
    for (var index = 0; index < notes.length; index++) {
        var note = notes[index];
        parts.push(note.pitch + ":" + (typeof note.tpc === "number" ? note.tpc : ""));
    }
    return parts.join("|");
}

function selectedPositionMap(pitches, maxSemitone)
{
    var map = {};
    if (!pitches) {
        return map;
    }

    for (var index = 0; index < pitches.length; index++) {
        var positions = positionsForPitch(pitches[index], maxSemitone);
        for (var positionIndex = 0; positionIndex < positions.length; positionIndex++) {
            var position = positions[positionIndex];
            map[position.string + ":" + position.semitone] = true;
        }
    }
    return map;
}

function selectedCellMap(notes, maxSemitone)
{
    var map = {};
    if (!notes) {
        return map;
    }

    for (var index = 0; index < notes.length; index++) {
        var note = notes[index];
        var positions = positionsForPitch(note.pitch, maxSemitone);
        for (var positionIndex = 0; positionIndex < positions.length; positionIndex++) {
            var position = positions[positionIndex];
            var key = position.string + ":" + position.semitone;
            if (!map[key]) {
                map[key] = {
                    pitch: note.pitch,
                    label: note.label,
                    order: index
                };
            }
        }
    }
    return map;
}

function selectedBestCellMap(notes, maxSemitone, avoidOpenStrings)
{
    var map = {};
    if (!notes) {
        return map;
    }

    for (var index = 0; index < notes.length; index++) {
        var note = notes[index];
        var position = bestPositionForPitch(note.pitch, maxSemitone,
                                            avoidOpenStrings);
        if (!position) {
            continue;
        }
        map[position.string + ":" + position.semitone] = {
            pitch: note.pitch,
            label: note.label,
            order: index
        };
    }
    return map;
}

function selectedLabelMap(notes, maxSemitone)
{
    var cells = selectedCellMap(notes, maxSemitone);
    var map = {};
    var keys = Object.keys(cells);
    for (var index = 0; index < keys.length; index++) {
        map[keys[index]] = cells[keys[index]].label;
    }
    return map;
}

function notesWithoutPositions(notes, maxSemitone)
{
    var result = [];
    if (!notes) {
        return result;
    }

    for (var index = 0; index < notes.length; index++) {
        var note = notes[index];
        if (positionsForPitch(note.pitch, maxSemitone).length === 0) {
            result.push(note);
        }
    }
    return result;
}

function selectionLabels(notes, limit)
{
    var count = typeof limit === "number"
              ? Math.min(limit, notes.length)
              : notes.length;
    var labels = [];
    for (var index = 0; index < count; index++) {
        labels.push(notes[index].label);
    }
    var text = labels.join(", ");
    if (count < notes.length) {
        text += " …";
    }
    return text;
}

function labelForPitch(notes, pitch)
{
    for (var index = 0; index < notes.length; index++) {
        if (notes[index].pitch === pitch) {
            return notes[index].label;
        }
    }
    return "";
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        STRINGS: STRINGS,
        DEFAULT_MAX_SEMITONE: DEFAULT_MAX_SEMITONE,
        SHARP_NAMES: SHARP_NAMES,
        FLAT_NAMES: FLAT_NAMES,
        TPC_NAMES: TPC_NAMES,
        noteName: noteName,
        tpcToName: tpcToName,
        pitchName: pitchName,
        cellName: cellName,
        positionsForPitch: positionsForPitch,
        bestPositionForPitch: bestPositionForPitch,
        buildBoard: buildBoard,
        buildPositions: buildPositions,
        collectSelectedNotes: collectSelectedNotes,
        selectionSignature: selectionSignature,
        selectedPositionMap: selectedPositionMap,
        selectedCellMap: selectedCellMap,
        selectedBestCellMap: selectedBestCellMap,
        selectedLabelMap: selectedLabelMap,
        notesWithoutPositions: notesWithoutPositions,
        selectionLabels: selectionLabels,
        labelForPitch: labelForPitch
    };
}
