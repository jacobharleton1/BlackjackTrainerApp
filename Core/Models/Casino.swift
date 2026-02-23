//
//  Casino.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct Casino: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var unlockLevel: Int
    var theme: String
    var tableCountRange: ClosedRange<Int>
    var ruleQuality: Double // 0..1, higher means better rules on average

    static let sample: [Casino] = [
        Casino(id: "house", name: "The House", unlockLevel: 1, theme: "Classic", tableCountRange: 3...6, ruleQuality: 0.55),
        Casino(id: "basement", name: "The Basement", unlockLevel: 3, theme: "Underground", tableCountRange: 4...8, ruleQuality: 0.62),
        Casino(id: "neon", name: "Neon Vault", unlockLevel: 6, theme: "Neon", tableCountRange: 6...10, ruleQuality: 0.72),
        Casino(id: "summit", name: "Summit Room", unlockLevel: 10, theme: "High Roller", tableCountRange: 8...12, ruleQuality: 0.82)
    ]
}
