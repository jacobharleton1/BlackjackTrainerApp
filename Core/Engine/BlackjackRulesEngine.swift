//
//  BlackjackRulesEngine.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct BlackjackRulesEngine {

    func bestMove(
        playerCards: [Card],
        dealerUpcard: Card,
        canDouble: Bool,
        canSplit: Bool,
        canSurrender: Bool,
        rules: TableRules
    ) -> BestMoveResult {

        let kind = classify(cards: playerCards)
        let up = dealerUpcardUpValue(dealerUpcard)

        // Surrender layer first (late surrender)
        if rules.lateSurrender && canSurrender {
            if shouldSurrender(kind: kind, dealerUp: up, rules: rules) {
                return BestMoveResult(action: .surrender, rationale: "Late surrender is best here under these rules.")
            }
        }

        // Pair strategy
        if case .pair(let p) = kind, canSplit {
            if let action = pairAction(pairValue: p, dealerUp: up, rules: rules, canDouble: canDouble) {
                return BestMoveResult(action: action, rationale: "Pair decision based on table rules and dealer upcard.")
            }
        }

        // Soft totals
        if case .soft(let s) = kind {
            let action = softAction(softTotal: s, dealerUp: up, rules: rules, canDouble: canDouble)
            return BestMoveResult(action: action, rationale: "Soft total decision based on optimal play for this rule set.")
        }

        // Hard totals
        if case .hard(let h) = kind {
            let action = hardAction(hardTotal: h, dealerUp: up, rules: rules, canDouble: canDouble)
            return BestMoveResult(action: action, rationale: "Hard total decision based on optimal play for this rule set.")
        }

        return BestMoveResult(action: .stand, rationale: "Fallback.")
    }

    private func dealerUpcardUpValue(_ card: Card) -> Int {
        if card.rank == .ace { return 11 }
        return card.value
    }

    private func classify(cards: [Card]) -> HandKind {
        if cards.count == 2 {
            let v1 = pairValue(cards[0])
            let v2 = pairValue(cards[1])
            if v1 == v2 {
                return .pair(v1)
            }
        }

        let totals = computeTotals(cards)
        if let soft = totals.softTotal {
            return .soft(soft)
        } else {
            return .hard(totals.hardTotal)
        }
    }

    private func pairValue(_ card: Card) -> Int {
        if card.rank == .ace { return 11 }
        return card.value
    }

    private func computeTotals(_ cards: [Card]) -> HandValue {
        var sum = 0
        var aceCount = 0
        for c in cards {
            sum += c.value
            if c.isAce { aceCount += 1 }
        }
        // Try to make one ace count as 11 if possible
        if aceCount > 0 && sum + 10 <= 21 {
            return HandValue(hardTotal: sum, softTotal: sum + 10)
        }
        return HandValue(hardTotal: sum, softTotal: nil)
    }

    // MARK: Surrender (Late)
    private func shouldSurrender(kind: HandKind, dealerUp: Int, rules: TableRules) -> Bool {
        // Common late surrender guidance for multi-deck, adjusted for S17/H17
        // Hard 16 vs 9/10/A, hard 15 vs 10, plus H17 can add 15 vs A in some charts.
        switch kind {
        case .hard(let h):
            if h == 16 && (dealerUp == 9 || dealerUp == 10 || dealerUp == 11) { return true }
            if h == 15 && dealerUp == 10 { return true }
            if rules.dealerRule == .hitsSoft17 && h == 15 && dealerUp == 11 { return true }
            return false
        default:
            return false
        }
    }

    // MARK: Pair decisions
    private func pairAction(pairValue: Int, dealerUp: Int, rules: TableRules, canDouble: Bool) -> PlayerAction? {
        // pairValue uses 11 for A, 10 for 10/J/Q/K
        switch pairValue {
        case 11: return .split
        case 10: return .stand
        case 9:
            if dealerUp == 7 || dealerUp >= 10 || dealerUp == 11 { return .stand }
            return .split
        case 8: return .split
        case 7:
            if dealerUp <= 7 { return .split }
            return .hit
        case 6:
            if dealerUp <= 6 { return .split }
            return .hit
        case 5:
            // treat as hard 10
            return nil
        case 4:
            if rules.doubleAfterSplit {
                if dealerUp == 5 || dealerUp == 6 { return .split }
            }
            return .hit
        case 3, 2:
            if dealerUp <= 7 { return .split }
            return .hit
        default:
            return nil
        }
    }

    // MARK: Soft totals
    private func softAction(softTotal: Int, dealerUp: Int, rules: TableRules, canDouble: Bool) -> PlayerAction {
        // softTotal is 13..21
        switch softTotal {
        case 20, 21:
            return .stand
        case 19:
            if canDouble && (dealerUp == 6) && rules.dealerRule == .hitsSoft17 {
                return .double
            }
            return .stand
        case 18:
            if canDouble && (dealerUp >= 3 && dealerUp <= 6) { return .double }
            if dealerUp == 2 || dealerUp == 7 || dealerUp == 8 { return .stand }
            return .hit
        case 17:
            if canDouble && (dealerUp >= 3 && dealerUp <= 6) { return .double }
            return .hit
        case 16, 15:
            if canDouble && (dealerUp >= 4 && dealerUp <= 6) { return .double }
            return .hit
        case 14, 13:
            if canDouble && (dealerUp == 5 || dealerUp == 6) { return .double }
            return .hit
        default:
            return .hit
        }
    }

    // MARK: Hard totals
    private func hardAction(hardTotal: Int, dealerUp: Int, rules: TableRules, canDouble: Bool) -> PlayerAction {
        switch hardTotal {
        case 17...21:
            return .stand
        case 16:
            if dealerUp <= 6 { return .stand }
            return .hit
        case 15:
            if dealerUp <= 6 { return .stand }
            return .hit
        case 13, 14:
            if dealerUp <= 6 { return .stand }
            return .hit
        case 12:
            if dealerUp >= 4 && dealerUp <= 6 { return .stand }
            return .hit
        case 11:
            if canDouble { return .double }
            return .hit
        case 10:
            if canDouble && dealerUp <= 9 { return .double }
            return .hit
        case 9:
            if canDouble && (dealerUp >= 3 && dealerUp <= 6) { return .double }
            return .hit
        default:
            return .hit
        }
    }
}
