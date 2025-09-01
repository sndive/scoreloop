//
//  TabNote.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import Foundation

enum Division: Int {
    case whole = 1
    case half = 2
    case quarter = 4
    case eighth = 8
    case sixteenth = 16
    case thirtySecond = 32
    case sixtyFourth = 64
}

struct Duration {
    let divisor: Division
    let isDotted: Bool

    var totalBeats: Double {
        let base = 4.0 / Double(divisor.rawValue)
        return isDotted ? base * 1.5 : base
    }
}

protocol ScoreNote {
    var duration: Duration { get }
}

struct GuitarNote: ScoreNote {
    let string: Int
    let fret: Int
    let duration: Duration
    let tieForward: Bool
}

struct Measure {
    let notes: [ScoreNote]
    let timeSignature: (beats: Int, unit: Division)
}

struct NotePosition: Equatable {
    let measureIndex: Int
    let noteIndex: Int
}

struct Score {
    var measures: [Measure]

    // Loop boundaries: indexPath of note in score
    var loopStart: NotePosition?
    var loopEnd: NotePosition?

    var cursor: NotePosition?
}

extension NotePosition: Comparable {
    static func < (lhs: NotePosition, rhs: NotePosition) -> Bool {
        if lhs.measureIndex != rhs.measureIndex {
            return lhs.measureIndex < rhs.measureIndex
        }
        return lhs.noteIndex < rhs.noteIndex
    }
}

