//
//  MeasureView.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import UIKit

class MeasureView: UIView {
    private let stringSpacing: CGFloat = 20
    private let noteSpacing: CGFloat = 40
    private let stringCount = 6

    init(measure: Measure, measureIndex: Int) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        // Add measure label
        let label = UILabel()
        label.text = "Measure \(measureIndex + 1)"
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            label.topAnchor.constraint(equalTo: topAnchor, constant: 4)
        ])

        // Add string lines
        for string in 1...stringCount {
            let line = UIView()
            line.backgroundColor = .lightGray
            addSubview(line)
            line.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                line.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
                line.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
                line.topAnchor.constraint(equalTo: label.bottomAnchor, constant: CGFloat(stringCount - string) * stringSpacing),
                line.heightAnchor.constraint(equalToConstant: 1)
            ])
        }

        // Add notes
        for (noteIndex, note) in measure.notes.enumerated() {
            guard let guitarNote = note as? GuitarNote else { continue }
            let noteView = NoteView(note: guitarNote, position: NotePosition(measureIndex: measureIndex, noteIndex: noteIndex))
            addSubview(noteView)
            noteView.translatesAutoresizingMaskIntoConstraints = false

            let yOffset = CGFloat(stringCount - guitarNote.string) * stringSpacing + label.frame.height

            NSLayoutConstraint.activate([
                noteView.widthAnchor.constraint(equalToConstant: 32),
                noteView.heightAnchor.constraint(equalToConstant: 24),
                noteView.topAnchor.constraint(equalTo: label.bottomAnchor, constant: yOffset - 12),
                noteView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: CGFloat(noteIndex) * noteSpacing + 16)
            ])
        }

        // Set height constraint for the measure view
        heightAnchor.constraint(equalToConstant: stringSpacing * CGFloat(stringCount) + 40).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

