//
//  TableSummary.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct TableSummary: Codable, Identifiable, Hashable {
    let id: String
    var tableName: String
    var seatsTotal: Int
    var seatsTaken: Int
    var rules: TableRules
    var heatSensitivity: Double // 0..1

    var seatsAvailable: Int { max(0, seatsTotal - seatsTaken) }
}
