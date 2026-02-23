//
//  StrategyTableStore.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/22/26.
//

import Foundation

enum DealerRule: String, Codable, Hashable {
    case H17
    case S17
}

enum PayoutRule: String, Codable, Hashable {
    case threeToTwo = "3:2"
    case sixToFive = "6:5"
}

enum SuggestedAction: String, Codable {
    case hit, stand, double, split, surrender
}

struct StrategyFile: Codable {
    let version: Int
    let tcMin: Int
    let tcMax: Int
    let tables: [StrategyTableBlob]
}

struct StrategyTableBlob: Codable {
    let id: String
    let decks: Int
    let dealerRule: DealerRule
    let payout: PayoutRule
    let rows: [String: [String: [String: StrategyCell]]]
    let insurance: [String: InsuranceCell]
}

struct StrategyCell: Codable {
    let best: SuggestedAction
    let win: Double
    let push: Double
    let loss: Double
}

struct InsuranceCell: Codable {
    let take: Bool
    let win: Double
    let push: Double
    let loss: Double
}

struct Suggestion {
    let action: SuggestedAction
    let win: Double
    let push: Double
    let loss: Double
}

final class StrategyTableStore {
    private let tcMin: Int
    private let tcMax: Int

    private var tableIndex: [TableKey: StrategyTableBlob] = [:]

    struct TableKey: Hashable {
        let decks: Int
        let dealerRule: DealerRule
        let payout: PayoutRule
    }

    init(file: StrategyFile) {
        self.tcMin = file.tcMin
        self.tcMax = file.tcMax
        for t in file.tables {
            tableIndex[TableKey(decks: t.decks, dealerRule: t.dealerRule, payout: t.payout)] = t
        }
    }

    static func loadFromBundle() throws -> StrategyTableStore {
        guard let url = Bundle.main.url(forResource: "strategy_tables_v1", withExtension: "json") else {
            throw NSError(domain: "StrategyTableStore", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing strategy_tables_v1.json in app bundle"])
        }
        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(StrategyFile.self, from: data)
        return StrategyTableStore(file: decoded)
    }

    func clampTC(_ tc: Int) -> Int {
        max(tcMin, min(tcMax, tc))
    }

    func suggestion(
        decks: Int,
        dealerRule: DealerRule,
        payout: PayoutRule,
        tc: Int,
        playerKey: String,
        dealerUp: String
    ) -> Suggestion? {
        let key = TableKey(decks: decks, dealerRule: dealerRule, payout: payout)
        guard let table = tableIndex[key] else { return nil }

        let tck = String(clampTC(tc))
        guard let upDict = table.rows[playerKey] else { return nil }
        guard let tcDict = upDict[dealerUp] else { return nil }
        guard let cell = tcDict[tck] else { return nil }

        return Suggestion(action: cell.best, win: cell.win, push: cell.push, loss: cell.loss)
    }

    func insuranceDecision(
        decks: Int,
        dealerRule: DealerRule,
        payout: PayoutRule,
        tc: Int
    ) -> InsuranceCell? {
        let key = TableKey(decks: decks, dealerRule: dealerRule, payout: payout)
        guard let table = tableIndex[key] else { return nil }

        return table.insurance[String(clampTC(tc))]
    }
}
