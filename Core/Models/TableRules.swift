//
//  TableRules.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct TableRules: Equatable, Codable {
    var decks: Int            // 4 or 6
    var dealerRule: DealerRule
    var payout: PayoutRule

    // Locked beta rules, not configurable:
    let surrenderOn: Bool = true
    let dasOn: Bool = true
    let resplitAcesOn: Bool = false
}
