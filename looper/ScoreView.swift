//
//  ScoreView.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import UIKit

class ScoreView: UIScrollView {
    let stack = UIStackView()

    private var loopStartView: LoopTabView!
    private var loopEndView: LoopTabView!
    private var cursorView = UIImageView(image: UIImage(named: "cursor"))
    var score: Score!

    init() {
        super.init(frame: .zero)
        stack.axis = .vertical
        stack.spacing = 16
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.widthAnchor.constraint(equalTo: widthAnchor)
        ])
        addSubview(cursorView)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(score: Score, showLoopTabs: Bool) {
        self.score = score
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for (i, measure) in score.measures.enumerated() {
            let measureView = MeasureView(measure: measure, measureIndex: i)
            stack.addArrangedSubview(measureView)
        }

        
        loopStartView?.removeFromSuperview()
        loopEndView?.removeFromSuperview()

        if showLoopTabs {
                loopStartView = LoopTabView(imageName: "leftTab", type: .start, scoreView: self)
                loopEndView = LoopTabView(imageName: "rightTab", type: .end, scoreView: self)
                addSubview(loopStartView)
                addSubview(loopEndView)
                layoutLoopTabs()
        }
        addSubview(cursorView)
        layoutCursor()
    }

    private func layoutLoopTabs() {
        guard let start = score.loopStart,
              let end = score.loopEnd,
              let startNoteView = noteView(at: start),
              let endNoteView = noteView(at: end) else { return }

        DispatchQueue.main.async {
            let startCenter = startNoteView.convert(startNoteView.bounds.center, to: self)
            let endCenter = endNoteView.convert(endNoteView.bounds.center, to: self)

            self.loopStartView.center = CGPoint(x: startCenter.x, y: startCenter.y)
            self.loopEndView.center = CGPoint(x: endCenter.x, y: endCenter.y)
        }
    }

    func layoutCursor() {
        guard let cursor = score.cursor,
                  let noteView = noteView(at: cursor) else { return }
        DispatchQueue.main.async {
            let center = noteView.convert(noteView.bounds.center, to: self)
            let adjustedY = center.y - self.contentOffset.y + self.safeAreaInsets.top
            self.cursorView.center = CGPoint(x: center.x, y: adjustedY - 30) // offset above note
        }
    }

    func noteView(at position: NotePosition) -> NoteView? {
        guard position.measureIndex < stack.arrangedSubviews.count,
              let measureView = stack.arrangedSubviews[position.measureIndex] as? MeasureView else { return nil }

        return measureView.subviews.compactMap { $0 as? NoteView }
            .first(where: { $0.position == position })
    }

    func nextNote(after position: NotePosition) -> NotePosition? {
        var measureIndex = position.measureIndex
        var noteIndex = position.noteIndex + 1

        while measureIndex < score.measures.count {
            let measure = score.measures[measureIndex]
            if noteIndex < measure.notes.count {
                return NotePosition(measureIndex: measureIndex, noteIndex: noteIndex)
            }
            measureIndex += 1
            noteIndex = 0
        }
        return nil
    }
}
