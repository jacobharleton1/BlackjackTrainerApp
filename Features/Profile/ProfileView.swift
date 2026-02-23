//
//  ProfileView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            Form {
                Section("User") {
                    Text("Level: \(store.user.level)")
                    Text("Bankroll: $\(store.user.bankroll)")
                    Text("XP: \(store.user.xp)")
                }

                Section("Display") {
                    Toggle("Show running count", isOn: Binding(
                        get: { store.user.showRunningCount },
                        set: { store.user.showRunningCount = $0; store.saveUser() }
                    ))
                    Toggle("Show true count", isOn: Binding(
                        get: { store.user.showTrueCount },
                        set: { store.user.showTrueCount = $0; store.saveUser() }
                    ))
                    Toggle("Show decks remaining", isOn: Binding(
                        get: { store.user.showDecksRemaining },
                        set: { store.user.showDecksRemaining = $0; store.saveUser() }
                    ))
                }
            }
            .navigationTitle("Profile")
        }
    }
}
