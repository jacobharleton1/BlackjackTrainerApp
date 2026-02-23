//
//  UserState.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct UserState: Codable, Hashable {
    var level: Int
    var bankroll: Int
    var xp: Int
    var streakDays: Int

    var showRunningCount: Bool
    var showTrueCount: Bool
    var showDecksRemaining: Bool

    var bettingRamp: BettingRamp

    static let `default`: UserState = .init(
        level: 1,
        bankroll: 1000,
        xp: 0,
        streakDays: 0,
        showRunningCount: true,
        showTrueCount: true,
        showDecksRemaining: false,
        bettingRamp: .defaultRamp
    )
}

struct BettingRamp: Codable, Hashable {
    var unitsAtTrueCount: [Int: Int] // TC -> units
    var unitSize: Int

    static let defaultRamp: BettingRamp = .init(
        unitsAtTrueCount: [
            Int.min: 1,
            -1: 1,
            0: 1,
            1: 2,
            2: 4,
            3: 6,
            4: 8
        ],
        unitSize: 10
    )

    func units(forTrueCount tc: Int) -> Int {
        // pick the highest key <= tc
        let keys = unitsAtTrueCount.keys.sorted()
        var best = keys.first ?? 1
        for k in keys where k <= tc { best = k }
        return max(1, unitsAtTrueCount[best] ?? 1)
    }

    func suggestedBet(trueCount tc: Int, rules: TableRules) -> Int {
        let bet = units(forTrueCount: tc) * unitSize
        return min(max(bet, rules.minBet), rules.maxBet)
    }
}
