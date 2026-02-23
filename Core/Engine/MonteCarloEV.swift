//
//  MonteCarloEV.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct ActionEVResult: Hashable {
    var action: PlayerAction
    var winProb: Double
    var pushProb: Double
    var loseProb: Double
    var evPerUnit: Double
}

final class MonteCarloEV {
    // Cache by serialized state so tapping Stats is instant after first compute.
    private var cache: [String: [ActionEVResult]] = [:]

    func evaluate(
        stateKey: String,
        actions: [PlayerAction],
        runs: Int,
        buildSimulator: () -> BlackjackSimulator
    ) -> [ActionEVResult] {

        if let cached = cache[stateKey] { return cached }

        var results: [ActionEVResult] = []
        results.reserveCapacity(actions.count)

        for action in actions {
            var wins = 0
            var pushes = 0
            var losses = 0
            var ev: Double = 0

            for _ in 0..<runs {
                let sim = buildSimulator()
                let outcome = sim.simulate(action: action)
                switch outcome.result {
                case .win:
                    wins += 1
                    ev += outcome.ev
                case .push:
                    pushes += 1
                    ev += outcome.ev
                case .lose:
                    losses += 1
                    ev += outcome.ev
                }
            }

            let total = Double(runs)
            results.append(
                ActionEVResult(
                    action: action,
                    winProb: Double(wins) / total,
                    pushProb: Double(pushes) / total,
                    loseProb: Double(losses) / total,
                    evPerUnit: ev / total
                )
            )
        }

        cache[stateKey] = results
        return results
    }
}

// Simulator protocol layer so Table can inject current situation.
enum SimResult { case win, push, lose }

struct SimOutcome {
    var result: SimResult
    var ev: Double // in units of original bet
}

protocol BlackjackSimulator {
    func simulate(action: PlayerAction) -> SimOutcome
}
