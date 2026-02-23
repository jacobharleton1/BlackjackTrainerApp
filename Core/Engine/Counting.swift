//
//  Counting.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

enum CountingSystem {
    case hiLo

    func runningCountDelta(for card: Card) -> Int {
        switch self {
        case .hiLo:
            switch card.rank {
            case .two, .three, .four, .five, .six: return 1
            case .seven, .eight, .nine: return 0
            default: return -1 // 10,J,Q,K,A
            }
        }
    }
}
