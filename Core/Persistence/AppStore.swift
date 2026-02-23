//
//  AppStore.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var user: UserState = .default
    @Published var casinos: [Casino] = Casino.sample

    @Published var lastSessionSummary: SessionSummary?

    private let persistence = LocalPersistence()

    init() {
        if let loaded: UserState = persistence.load(UserState.self, key: "user_state") {
            self.user = loaded
        }
        if let loadedSummary: SessionSummary = persistence.load(SessionSummary.self, key: "last_session") {
            self.lastSessionSummary = loadedSummary
        }
    }

    func saveUser() {
        persistence.save(user, key: "user_state")
    }

    func saveLastSession(_ summary: SessionSummary) {
        lastSessionSummary = summary
        persistence.save(summary, key: "last_session")
    }

    func addXP(_ amount: Int) {
        user.xp += max(0, amount)
        while user.xp >= xpNeededForNextLevel(level: user.level) {
            user.xp -= xpNeededForNextLevel(level: user.level)
            user.level += 1
        }
        saveUser()
    }

    func addBankroll(_ delta: Int) {
        user.bankroll = max(0, user.bankroll + delta)
        saveUser()
    }

    private func xpNeededForNextLevel(level: Int) -> Int {
        // smooth curve
        200 + (level * 75)
    }
}
