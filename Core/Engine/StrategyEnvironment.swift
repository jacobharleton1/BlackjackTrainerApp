//
//  StrategyEnvironment.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/22/26.
//

import SwiftUI

private struct StrategyStoreKey: EnvironmentKey {
    static let defaultValue: StrategyTableStore? = nil
}

extension EnvironmentValues {
    var strategyStore: StrategyTableStore? {
        get { self[StrategyStoreKey.self] }
        set { self[StrategyStoreKey.self] = newValue }
    }
}
