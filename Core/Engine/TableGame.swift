//
//  TableGame.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct PlayerHand: Codable, Hashable {
    var cards: [Card]
    var bet: Int
    var isCompleted: Bool
    var didDouble: Bool
    var didSurrender: Bool
}

struct DealerHand: Codable, Hashable {
    var cards: [Card]
}

struct TableGameState: Codable, Hashable {
    var rules: TableRules
    var shoe: ShoeState

    var runningCount: Int
    var hands: [PlayerHand]
    var dealer: DealerHand
    var activeHandIndex: Int

    var roundNumber: Int
    var bankrollAtStart: Int

    var seatsTotal: Int
    var seatsTaken: Int

    var isRoundOver: Bool
}

final class TableGame {
    private let countingSystem: CountingSystem = .hiLo
    private let engine = BlackjackRulesEngine()

    private(set) var state: TableGameState
    private(set) var tracker = DecisionTracker()

    init(rules: TableRules, seed: UInt64, bankroll: Int, seatsTotal: Int, seatsTaken: Int) {
        let shoe = ShoeFactory.newShoe(decks: rules.decks, penetration: rules.penetration, seed: seed)
        self.state = TableGameState(
            rules: rules,
            shoe: shoe,
            runningCount: 0,
            hands: [],
            dealer: DealerHand(cards: []),
            activeHandIndex: 0,
            roundNumber: 0,
            bankrollAtStart: bankroll,
            seatsTotal: seatsTotal,
            seatsTaken: seatsTaken,
            isRoundOver: true
        )
    }

    var trueCount: Int {
        let decksRemaining = max(0.25, state.shoe.decksRemainingApprox)
        return Int(round(Double(state.runningCount) / decksRemaining))
    }

    func startNewRound(bet: Int) {
        guard state.isRoundOver else { return }
        state.roundNumber += 1
        state.isRoundOver = false
        state.hands = [PlayerHand(cards: [], bet: bet, isCompleted: false, didDouble: false, didSurrender: false)]
        state.dealer = DealerHand(cards: [])
        state.activeHandIndex = 0

        dealCard(toPlayerHand: 0)
        dealCardToDealer()
        dealCard(toPlayerHand: 0)
        dealCardToDealer(hidden: true)
    }

    func bestMove() -> BestMoveResult? {
        guard !state.isRoundOver else { return nil }
        let idx = state.activeHandIndex
        guard idx < state.hands.count else { return nil }
        let hand = state.hands[idx]
        guard !hand.isCompleted else { return nil }
        guard let dealerUp = state.dealer.cards.first else { return nil }

        let canDouble = hand.cards.count == 2 && !hand.didDouble
        let canSplit = hand.cards.count == 2 && state.hands.count < (state.rules.maxSplits + 1)
        let canSurrender = state.rules.lateSurrender && hand.cards.count == 2 && !hand.didSurrender

        return engine.bestMove(
            playerCards: hand.cards,
            dealerUpcard: dealerUp,
            canDouble: canDouble,
            canSplit: canSplit,
            canSurrender: canSurrender,
            rules: state.rules
        )
    }

    func apply(action: PlayerAction) -> (optimal: BestMoveResult?) {
        guard !state.isRoundOver else { return (nil) }
        guard let optimal = bestMove() else { return (nil) }

        let contextKey = contextKeyForDecision(optimal: optimal)
        tracker.record(userAction: action, optimal: optimal.action, contextKey: contextKey)

        switch action {
        case .hit:
            hit()
        case .stand:
            stand()
        case .double:
            doubleDown()
        case .split:
            split()
        case .surrender:
            surrender()
        }
        return (optimal)
    }

    private func hit() {
        let idx = state.activeHandIndex
        dealCard(toPlayerHand: idx)
        if playerTotalExceeds21(state.hands[idx].cards) {
            state.hands[idx].isCompleted = true
            advanceIfNeeded()
        }
    }

    private func stand() {
        let idx = state.activeHandIndex
        state.hands[idx].isCompleted = true
        advanceIfNeeded()
    }

    private func doubleDown() {
        let idx = state.activeHandIndex
        guard state.hands[idx].cards.count == 2 else { return }
        state.hands[idx].didDouble = true
        state.hands[idx].bet *= 2
        dealCard(toPlayerHand: idx)
        state.hands[idx].isCompleted = true
        advanceIfNeeded()
    }

    private func split() {
        let idx = state.activeHandIndex
        guard state.hands[idx].cards.count == 2 else { return }
        let c1 = state.hands[idx].cards[0]
        let c2 = state.hands[idx].cards[1]

        var handA = PlayerHand(cards: [c1], bet: state.hands[idx].bet, isCompleted: false, didDouble: false, didSurrender: false)
        var handB = PlayerHand(cards: [c2], bet: state.hands[idx].bet, isCompleted: false, didDouble: false, didSurrender: false)

        state.hands[idx] = handA
        state.hands.insert(handB, at: idx + 1)

        dealCard(toPlayerHand: idx)
        dealCard(toPlayerHand: idx + 1)
    }

    private func surrender() {
        let idx = state.activeHandIndex
        state.hands[idx].didSurrender = true
        state.hands[idx].isCompleted = true
        advanceIfNeeded()
    }

    private func advanceIfNeeded() {
        // move to next active hand or dealer play then settle
        while state.activeHandIndex < state.hands.count, state.hands[state.activeHandIndex].isCompleted {
            state.activeHandIndex += 1
        }
        if state.activeHandIndex >= state.hands.count {
            dealerPlayAndSettle()
        }
    }

    private func dealerPlayAndSettle() {
        // reveal dealer hole card if present
        if state.dealer.cards.count >= 2 {
            // hole card already in array
        } else {
            // safety
            dealCardToDealer()
        }

        while true {
            let totalInfo = totals(state.dealer.cards)
            let hard = totalInfo.hard
            let soft = totalInfo.soft

            if soft != nil {
                let s = soft!
                if s >= 18 { break }
                if s == 17 && state.rules.dealerRule == .standsSoft17 { break }
                dealCardToDealer()
                continue
            } else {
                if hard >= 17 { break }
                dealCardToDealer()
                continue
            }
        }

        state.isRoundOver = true
    }

    // MARK: Dealing
    private func drawCard() -> Card {
        if state.shoe.reachedCutCard {
            // reshuffle on next draw in a simple way
            state.shoe = ShoeFactory.newShoe(decks: state.rules.decks, penetration: state.rules.penetration, seed: state.shoe.seed &+ UInt64(state.roundNumber + 1))
            state.runningCount = 0
        }
        let card = state.shoe.cards[state.shoe.index]
        state.shoe.index += 1
        state.runningCount += countingSystem.runningCountDelta(for: card)
        return card
    }

    private func dealCard(toPlayerHand index: Int) {
        let card = drawCard()
        state.hands[index].cards.append(card)
    }

    private func dealCardToDealer(hidden: Bool = false) {
        let card = drawCard()
        state.dealer.cards.append(card)
        // hidden card still affects running count in real life only once seen, but for training:
        // keep it counted because the user sees count or can toggle it. Later you can add "unseen count" mode.
        _ = hidden
    }

    // MARK: Helpers
    private func totals(_ cards: [Card]) -> (hard: Int, soft: Int?) {
        var sum = 0
        var aces = 0
        for c in cards {
            sum += c.value
            if c.isAce { aces += 1 }
        }
        if aces > 0 && sum + 10 <= 21 {
            return (sum, sum + 10)
        }
        return (sum, nil)
    }

    private func playerTotalExceeds21(_ cards: [Card]) -> Bool {
        let t = totals(cards)
        return (t.soft ?? t.hard) > 21
    }

    private func contextKeyForDecision(optimal: BestMoveResult) -> String {
        let dealerUp = state.dealer.cards.first?.display ?? "?"
        let idx = state.activeHandIndex
        let hand = state.hands.indices.contains(idx) ? state.hands[idx].cards.map(\.display).joined(separator: ",") : "?"
        return "H[\(hand)]_D[\(dealerUp)]_OPT[\(optimal.action.rawValue)]"
    }
}
