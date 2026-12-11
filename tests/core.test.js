// SPDX-License-Identifier: GPL-3.0-only

const test = require("node:test");
const assert = require("node:assert/strict");

const Core = require("../src/shared/ui/violin_core.js");

function note(pitch, tpc) {
    return { pitch: pitch, tpc: tpc };
}

function chord(notes) {
    return { notes: notes };
}

function score(elements) {
    return { selection: { elements: elements } };
}

test("open-string tuning is G3 D4 A4 E5", () => {
    assert.deepEqual(
        Core.STRINGS.map((s) => [s.name, s.openPitch, s.label]),
        [
            ["E", 76, "E5"],
            ["A", 69, "A4"],
            ["D", 62, "D4"],
            ["G", 55, "G3"]
        ]
    );
});

test("buildBoard creates four rows and maxSemitone + 1 cells", () => {
    const board = Core.buildBoard(30);
    assert.equal(board.length, 4);
    assert.equal(board[0].name, "E");
    assert.equal(board[3].name, "G");
    assert.equal(board[0].cells.length, 31);
    assert.equal(board[0].cells[0].pitch, 76);
    assert.equal(board[0].cells[0].name, "E");
    assert.equal(board[3].cells[0].pitch, 55);
    assert.equal(board[3].cells[0].name, "G");
    assert.equal(board[0].cells[30].pitch, 106);
    assert.equal(board[0].cells[30].name, "A♯");
});

test("buildPositions exposes the reference finger stops", () => {
    const positions = Core.buildPositions();
    assert.equal(positions.length, 7);
    assert.deepEqual(positions[0], {
        number: 1,
        label: "1st position",
        fingers: [2, 4, 5, 7]
    });
    assert.deepEqual(positions[2], {
        number: 3,
        label: "3rd position",
        fingers: [5, 7, 9, 10]
    });
    assert.deepEqual(positions[6].fingers, [12, 14, 16, 17]);
    assert.equal(positions[2].fingers[0], positions[0].fingers[2]);
});

test("positions read the natural notes of the G string", () => {
    const gRow = Core.buildBoard(30)[3];
    const names = Core.buildPositions().map(position =>
        position.fingers.map(finger => gRow.cells[finger].name)
    );
    assert.deepEqual(names, [
        ["A", "B", "C", "D"],
        ["B", "C", "D", "E"],
        ["C", "D", "E", "F"],
        ["D", "E", "F", "G"],
        ["E", "F", "G", "A"],
        ["F", "G", "A", "B"],
        ["G", "A", "B", "C"]
    ]);
});

test("buildPositions returns fresh finger arrays", () => {
    const first = Core.buildPositions();
    first[0].fingers.push(99);
    assert.deepEqual(Core.buildPositions()[0].fingers, [2, 4, 5, 7]);
});

test("positionsForPitch returns every matching string and semitone", () => {
    assert.deepEqual(Core.positionsForPitch(55, 30), [{ string: 3, semitone: 0 }]);
    assert.deepEqual(Core.positionsForPitch(62, 30), [
        { string: 2, semitone: 0 },
        { string: 3, semitone: 7 }
    ]);
    assert.deepEqual(Core.positionsForPitch(69, 30), [
        { string: 1, semitone: 0 },
        { string: 2, semitone: 7 },
        { string: 3, semitone: 14 }
    ]);
    assert.deepEqual(Core.positionsForPitch(76, 30), [
        { string: 0, semitone: 0 },
        { string: 1, semitone: 7 },
        { string: 2, semitone: 14 },
        { string: 3, semitone: 21 }
    ]);
    assert.deepEqual(Core.positionsForPitch(67, 30), [
        { string: 2, semitone: 5 },
        { string: 3, semitone: 12 }
    ]);
    assert.deepEqual(Core.positionsForPitch(71, 30), [
        { string: 1, semitone: 2 },
        { string: 2, semitone: 9 },
        { string: 3, semitone: 16 }
    ]);
});

test("positionsForPitch respects the range limit", () => {
    assert.deepEqual(Core.positionsForPitch(76, 12), [
        { string: 0, semitone: 0 },
        { string: 1, semitone: 7 }
    ]);
    assert.deepEqual(Core.positionsForPitch(108, 30), []);
});

test("bestPositionForPitch picks the position closest to the nut", () => {
    assert.deepEqual(Core.bestPositionForPitch(76, 30), { string: 0, semitone: 0 });
    assert.deepEqual(Core.bestPositionForPitch(74, 30), { string: 1, semitone: 5 });
    assert.deepEqual(Core.bestPositionForPitch(71, 30), { string: 1, semitone: 2 });
    assert.deepEqual(Core.bestPositionForPitch(67, 30), { string: 2, semitone: 5 });
    assert.deepEqual(Core.bestPositionForPitch(55, 30), { string: 3, semitone: 0 });
});

test("bestPositionForPitch can avoid open strings", () => {
    assert.deepEqual(Core.bestPositionForPitch(76, 30, true),
                     { string: 1, semitone: 7 });
    assert.deepEqual(Core.bestPositionForPitch(69, 30, true),
                     { string: 2, semitone: 7 });
    assert.deepEqual(Core.bestPositionForPitch(55, 30, true),
                     { string: 3, semitone: 0 });
});

test("bestPositionForPitch respects the range and out-of-range notes", () => {
    assert.deepEqual(Core.bestPositionForPitch(76, 12), { string: 0, semitone: 0 });
    assert.deepEqual(Core.bestPositionForPitch(76, 12, true),
                     { string: 1, semitone: 7 });
    assert.equal(Core.bestPositionForPitch(108, 30), null);
    assert.equal(Core.bestPositionForPitch(54, 30), null);
});

test("pitch names use concert octave numbers", () => {
    assert.equal(Core.noteName(60), "C4");
    assert.equal(Core.noteName(61), "C♯4");
    assert.equal(Core.noteName(70, true), "B♭4");
    assert.equal(Core.noteName(55), "G3");
    assert.equal(Core.noteName(76), "E5");
});

test("tpcToName handles flats, naturals, sharps, and invalid values", () => {
    assert.equal(Core.tpcToName(-1), "F♭♭");
    assert.equal(Core.tpcToName(0), "C♭♭");
    assert.equal(Core.tpcToName(10), "A♭");
    assert.equal(Core.tpcToName(13), "F");
    assert.equal(Core.tpcToName(14), "C");
    assert.equal(Core.tpcToName(19), "B");
    assert.equal(Core.tpcToName(22), "G♯");
    assert.equal(Core.tpcToName(24), "A♯");
    assert.equal(Core.tpcToName(33), "B♯♯");
    assert.equal(Core.tpcToName(-2), "");
    assert.equal(Core.tpcToName(34), "");
    assert.equal(Core.tpcToName(undefined), "");
});

test("pitchName preserves enharmonic spelling and falls back to sharps", () => {
    assert.equal(Core.pitchName(68, 10), "A♭4");
    assert.equal(Core.pitchName(68, 22), "G♯4");
    assert.equal(Core.pitchName(68, undefined), "G♯4");
    assert.equal(Core.pitchName(60, 14), "C4");
});

test("collectSelectedNotes reads a single selected note", () => {
    const result = Core.collectSelectedNotes(score([note(67, 15)]));
    assert.deepEqual(result.pitches, [67]);
    assert.equal(result.notes[0].label, "G4");
    assert.equal(result.signature, "67:15");
});

test("collectSelectedNotes expands the parent chord of a selected note", () => {
    const selected = note(67, 15);
    selected.parent = chord([
        selected,
        note(71, 19),
        note(74, 16)
    ]);

    const result = Core.collectSelectedNotes(score([selected]));
    assert.deepEqual(result.pitches, [67, 71, 74]);
    assert.equal(Core.selectionLabels(result.notes), "G4, B4, D5");
});

test("collectSelectedNotes supports chord elements and deduplicates pitches", () => {
    const result = Core.collectSelectedNotes(score([
        chord([note(68, 10), note(68, 22), note(72, 14)]),
        note(72, 14),
        { type: "rest" }
    ]));

    assert.deepEqual(result.pitches, [68, 72]);
    assert.equal(result.notes[0].label, "A♭4");
    assert.equal(result.notes[1].label, "C5");
});

test("collectSelectedNotes supports a range-like list of notes", () => {
    const result = Core.collectSelectedNotes(score([
        note(55, 15),
        note(62, 16),
        note(69, 17),
        note(76, 18)
    ]));

    assert.deepEqual(result.pitches, [55, 62, 69, 76]);
    assert.equal(Core.selectionLabels(result.notes), "G3, D4, A4, E5");
});

test("collectSelectedNotes is safe without a score or selection", () => {
    assert.deepEqual(Core.collectSelectedNotes(null), {
        notes: [],
        pitches: [],
        signature: ""
    });
    assert.deepEqual(Core.collectSelectedNotes({}), {
        notes: [],
        pitches: [],
        signature: ""
    });

    const broken = {};
    Object.defineProperty(broken, "selection", {
        get: function() { throw new Error("no selection"); }
    });
    assert.deepEqual(Core.collectSelectedNotes(broken).pitches, []);
});

test("selectionSignature changes when spelling changes", () => {
    const flat = Core.selectionSignature([{ pitch: 68, tpc: 10 }]);
    const sharp = Core.selectionSignature([{ pitch: 68, tpc: 22 }]);
    assert.notEqual(flat, sharp);
});

test("selectedLabelMap labels every occurrence of each pitch", () => {
    const map = Core.selectedLabelMap([
        { pitch: 67, label: "G4" },
        { pitch: 64, label: "E4" }
    ], 30);

    assert.equal(map["2:5"], "G4");
    assert.equal(map["3:12"], "G4");
    assert.equal(map["2:2"], "E4");
    assert.equal(map["3:9"], "E4");
});

test("selectedCellMap labels every occurrence with pitch and order", () => {
    const notes = [
        { pitch: 67, label: "G4" },
        { pitch: 64, label: "E4" }
    ];
    const map = Core.selectedCellMap(notes, 30);

    assert.deepEqual(map["2:5"], { pitch: 67, label: "G4", order: 0 });
    assert.deepEqual(map["3:12"], { pitch: 67, label: "G4", order: 0 });
    assert.deepEqual(map["2:2"], { pitch: 64, label: "E4", order: 1 });
    assert.deepEqual(map["3:9"], { pitch: 64, label: "E4", order: 1 });
    assert.deepEqual(Core.selectedCellMap(null, 30), {});
});

test("selectedBestCellMap marks one cell per note", () => {
    const notes = [
        { pitch: 67, label: "G4" },
        { pitch: 71, label: "B4" },
        { pitch: 74, label: "D5" },
        { pitch: 76, label: "E5" }
    ];
    const map = Core.selectedBestCellMap(notes, 30);

    assert.deepEqual(Object.keys(map).sort(),
                     ["0:0", "1:2", "1:5", "2:5"]);
    assert.deepEqual(map["2:5"], { pitch: 67, label: "G4", order: 0 });
    assert.deepEqual(map["1:2"], { pitch: 71, label: "B4", order: 1 });
    assert.deepEqual(map["1:5"], { pitch: 74, label: "D5", order: 2 });
    assert.deepEqual(map["0:0"], { pitch: 76, label: "E5", order: 3 });
    assert.deepEqual(Core.selectedBestCellMap(null, 30), {});
});

test("selectedBestCellMap avoids open strings and skips unmapped notes", () => {
    const notes = [
        { pitch: 76, label: "E5" },
        { pitch: 108, label: "C8" }
    ];
    const map = Core.selectedBestCellMap(notes, 30, true);

    assert.deepEqual(Object.keys(map), ["1:7"]);
    assert.deepEqual(map["1:7"], { pitch: 76, label: "E5", order: 0 });
});

test("notesWithoutPositions reports notes outside the range", () => {
    const outside = Core.notesWithoutPositions([
        { pitch: 67, label: "G4" },
        { pitch: 108, label: "C8" }
    ], 30);

    assert.equal(outside.length, 1);
    assert.equal(outside[0].label, "C8");
    assert.equal(Core.notesWithoutPositions([{ pitch: 54 }], 0)[0].pitch, 54);
});

test("selectionLabels can cap a long summary", () => {
    const notes = [
        { pitch: 55, label: "G3" },
        { pitch: 57, label: "A3" },
        { pitch: 59, label: "B3" },
        { pitch: 60, label: "C4" }
    ];

    assert.equal(Core.selectionLabels(notes, 2), "G3, A3 …");
    assert.equal(Core.selectionLabels(notes), "G3, A3, B3, C4");
});

test("labelForPitch finds the selected spelling", () => {
    const notes = [
        { pitch: 68, label: "A♭4" },
        { pitch: 72, label: "C5" }
    ];
    assert.equal(Core.labelForPitch(notes, 68), "A♭4");
    assert.equal(Core.labelForPitch(notes, 60), "");
});
