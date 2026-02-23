//
//  DecisionTracker.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

final class DecisionTracker {
    private(set) var correct = 0
    private(set) var total = 0
    private var mistakeCounts: [String: Int] = [:]

    func record(userAction: PlayerAction, optimal: PlayerAction, contextKey: String) {
        total += 1
        if userAction == optimal {
            correct += 1
        } else {
            mistakeCounts[contextKey, default: 0] += 1
        }
    }

    func summary(bankrollDelta: Int, evDeltaEstimate: Double, handsPlayed: Int) -> SessionSummary {
        let top = mistakeCounts
            .map { MistakeSummary(key: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
            .prefix(5)
        return SessionSummary(
            timestamp: Date(),
            handsPlayed: handsPlayed,
            correctDecisions: correct,
            totalDecisions: total,
            bankrollDelta: bankrollDelta,
            evDeltaEstimate: evDeltaEstimate,
            topMistakes: Array(top)
        )
    }
}
