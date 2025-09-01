//
//  ScoreViewController.swift
//  looper
//
//  Created by Anton Tropashko on 1.09.25.
//
import UIKit

class ScoreViewController: UIViewController {
    private var score = generateRandomScore()
    private let scoreView = ScoreView()
    private var isLoopingEnabled = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Guitar Tab"
        view.backgroundColor = .systemBackground
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Loop",
            style: .plain,
            target: self,
            action: #selector(toggleLoopMode)
        )
        
        view.addSubview(scoreView)
        scoreView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scoreView.topAnchor.constraint(equalTo: view.topAnchor),
            scoreView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scoreView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scoreView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        scoreView.render(score: score, showLoopTabs: isLoopingEnabled)
    }


    static func generateRandomScore() -> Score {
        var measures: [Measure] = []
        for _ in 0..<5 {
            let notes = (0..<4).map { _ in
                GuitarNote(
                    string: Int.random(in: 1...6),
                    fret: Int.random(in: 0...12),
                    duration: Duration(divisor: .quarter, isDotted: Bool.random()),
                    tieForward: false
                )
            }
            measures.append(Measure(notes: notes, timeSignature: (4, .quarter)))
        }
        var score = Score(measures: measures)
        score.cursor = NotePosition(measureIndex: 0, noteIndex: 0)
        return score
    }

    func isCursorInsideLoop() -> Bool {
        guard let cursor = score.cursor,
              let start = score.loopStart,
              let end = score.loopEnd else { return false }

        return cursor >= start && cursor <= end
    }
    
    @objc private func toggleLoopMode() {
        if isCursorInsideLoop() {
            isLoopingEnabled.toggle()
        } else {
            setLoopToCursorMeasure()
            isLoopingEnabled = true
        }
        scoreView.render(score: score, showLoopTabs: isLoopingEnabled)
    }

    @objc private func setLoopToCursorMeasure() {
        guard let cursor = score.cursor else {
            assertionFailure()
            return
        }
        let measureIndex = cursor.measureIndex
        guard measureIndex < score.measures.count else {
            assertionFailure("empty score")
            return
        }

        let measure = score.measures[measureIndex]
        guard !measure.notes.isEmpty else {
            assertionFailure("no measures")
            return
        }

        score.loopStart = NotePosition(measureIndex: measureIndex, noteIndex: 0)
        score.loopEnd = NotePosition(measureIndex: measureIndex, noteIndex: measure.notes.count - 1)

        scoreView.render(score: score, showLoopTabs: isLoopingEnabled)
    }
}

import SwiftUI

struct ScoreViewControllerWrapper: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        return UINavigationController(rootViewController: ScoreViewController())
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // You can pass updates here if needed later
    }
}
