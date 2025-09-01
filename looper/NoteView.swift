//
//  NoteView.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import UIKit

class NoteView: UILabel {
    let position: NotePosition
    let string: Int

    init(note: GuitarNote, position: NotePosition) {
        self.position = position
        self.string = note.string
        super.init(frame: .zero)

        text = "\(note.fret)"
        textAlignment = .center
        backgroundColor = .white
        font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .bold)
        layer.cornerRadius = 4
        layer.masksToBounds = true

        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 32).isActive = true
        heightAnchor.constraint(equalToConstant: 24).isActive = true
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
