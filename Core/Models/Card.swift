//
//  Card.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

enum Suit: String, Codable, CaseIterable {
    case spades, hearts, diamonds, clubs
}

enum Rank: Int, Codable, CaseIterable {
    case ace = 1
    case two = 2, three, four, five, six, seven, eight, nine, ten
    case jack = 11, queen = 12, king = 13

    var pipValue: Int {
        switch self {
        case .ace: return 1
        case .jack, .queen, .king: return 10
        default: return min(self.rawValue, 10)
        }
    }
}

struct Card: Codable, Hashable {
    let rank: Rank
    let suit: Suit

    var isAce: Bool { rank == .ace }
    var value: Int { rank.pipValue }
    var display: String {
        let r: String
        switch rank {
        case .ace: r = "A"
        case .jack: r = "J"
        case .queen: r = "Q"
        case .king: r = "K"
        default: r = "\(rank.rawValue)"
        }
        let s: String
        switch suit {
        case .spades: s = "♠︎"
        case .hearts: s = "♥︎"
        case .diamonds: s = "♦︎"
        case .clubs: s = "♣︎"
        }
        return "\(r)\(s)"
    }
}
