//
//  HandValue.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation

struct HandValue: Hashable {
    var hardTotal: Int
    var softTotal: Int? // if an ace can be 11
    var isSoft: Bool { softTotal != nil }
}

enum HandKind: Hashable {
    case hard(Int)
    case soft(Int) // soft total, like A+6 = soft 17
    case pair(Int) // pair value 2..11 (treat A as 11)
}
