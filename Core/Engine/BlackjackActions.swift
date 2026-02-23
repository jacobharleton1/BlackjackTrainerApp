//
//  BlackjackActions.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

enum PlayerAction: String, Codable, CaseIterable {
    case hit
    case stand
    case double
    case split
    case surrender
}

struct BestMoveResult: Hashable {
    var action: PlayerAction
    var rationale: String
}
