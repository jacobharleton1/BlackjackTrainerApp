//
//  Shoe.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct ShoeState: Codable, Hashable {
    var seed: UInt64
    var cards: [Card]
    var index: Int
    var decks: Int
    var penetration: Double

    var remaining: Int { max(0, cards.count - index) }
    var total: Int { cards.count }

    var decksRemainingApprox: Double {
        Double(remaining) / 52.0
    }

    var reachedCutCard: Bool {
        let cutIndex = Int(Double(total) * penetration)
        return index >= cutIndex
    }
}

enum ShoeFactory {
    static func newShoe(decks: Int, penetration: Double, seed: UInt64) -> ShoeState {
        var cards: [Card] = []
        cards.reserveCapacity(decks * 52)
        for _ in 0..<decks {
            for suit in Suit.allCases {
                for rank in Rank.allCases {
                    cards.append(Card(rank: rank, suit: suit))
                }
            }
        }
        var rng = SeededRNG(seed: seed)
        rng.shuffle(&cards)
        return ShoeState(seed: seed, cards: cards, index: 0, decks: decks, penetration: penetration)
    }
}
