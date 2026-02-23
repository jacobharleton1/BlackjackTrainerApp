//
//  BlackjackTrainerApp.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

@main
struct BlackjackTrainerApp: App {
    @StateObject private var store = AppStore()
    private let strategyStore: StrategyTableStore?

    init() {
        self.strategyStore = try? StrategyTableStore.loadFromBundle()
        if self.strategyStore == nil {
            print("Failed to load strategy_tables_v1.json. Did you add it to the app target?")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environment(\.strategyStore, strategyStore)
        }
    }
}
