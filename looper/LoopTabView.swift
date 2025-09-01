//
//  LoopTabView.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import UIKit

enum LoopTabType {
    case start
    case end
}

class LoopTabView: UIImageView {
    private var panGesture: UIPanGestureRecognizer!
    private let type: LoopTabType
    private weak var scoreView: ScoreView?

    init(imageName: String, type: LoopTabType, scoreView: ScoreView) {
        self.type = type
        self.scoreView = scoreView
        super.init(frame: .zero)
        image = UIImage(named: imageName)
        if let image {
            frame.size = image.size
        } else {
            assertionFailure()
        }
        isUserInteractionEnabled = true
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        addGestureRecognizer(panGesture)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let scoreView = scoreView else { return }
        let translation = gesture.translation(in: scoreView)
        center.x += translation.x
        gesture.setTranslation(.zero, in: scoreView)

        if gesture.state == .ended {
            snapToNearestNote()
        }
    }

    private func snapToNearestNote() {
        guard let scoreView = scoreView else { return }

        var closestNote: (view: NoteView, distance: CGFloat)? = nil

        for case let measureView as MeasureView in scoreView.stack.arrangedSubviews {
            for subview in measureView.subviews {
                guard let noteView = subview as? NoteView else { continue }
                let noteCenter = noteView.convert(noteView.bounds.center, to: scoreView)
                let distance = abs(noteCenter.x - center.x)

                if closestNote == nil || distance < closestNote!.distance {
                    closestNote = (noteView, distance)
                }
            }
        }

        if let noteView = closestNote?.view {
            let noteCenter = noteView.convert(noteView.bounds.center, to: scoreView)
            center.x = noteCenter.x

            switch type {
            case .start:
                scoreView.score.loopStart = noteView.position
            case .end:
                scoreView.score.loopEnd = noteView.position
            }

            scoreView.setNeedsLayout()
        }

        if let score = scoreView.score {
            if let start = score.loopStart, let end = score.loopEnd {
                if start == end {
                    // Find next note after start
                    let next = scoreView.nextNote(after: start)
                    if let next = next {
                        if type == .start {
                            scoreView.score.loopEnd = next
                        } else {
                            scoreView.score.loopStart = start
                            scoreView.score.loopEnd = next
                        }
                    }
                }
            }
        }
        if let score = scoreView.score {
            if let cursor = score.cursor,
               let start = score.loopStart,
               let end = score.loopEnd,
               !(cursor >= start && cursor <= end) {

                // Move cursor to first note inside loop
                scoreView.score.cursor = start
                scoreView.layoutCursor()
            }
        }
    }
}

extension CGRect {
        var center: CGPoint {
            return CGPoint(x: midX, y: midY)
        }
    }
