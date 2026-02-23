//
//  SessionSummary.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct SessionSummary: Codable, Hashable {
    var timestamp: Date
    var handsPlayed: Int
    var correctDecisions: Int
    var totalDecisions: Int
    var bankrollDelta: Int
    var evDeltaEstimate: Double
    var topMistakes: [MistakeSummary]
}

struct MistakeSummary: Codable, Hashable, Identifiable {
    var id: String { key }
    var key: String
    var count: Int
}
