//
//  HomeView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    header

                    casinoCarousel

                    NavigationLink {
                        ChallengeSetupView()
                    } label: {
                        PrimaryCard(title: "Challenge Mode", subtitle: "Train count, true count, and speed drills", icon: "bolt.fill")
                    }

                    if let last = store.lastSessionSummary {
                        SessionCard(summary: last)
                    }
                }
                .padding()
            }
            .navigationTitle("Blackjack Trainer")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatPill(label: "Level", value: "\(store.user.level)")
                StatPill(label: "Bankroll", value: "$\(store.user.bankroll)")
                StatPill(label: "Streak", value: "\(store.user.streakDays)d")
            }
            Text("Get paid for perfect decisions.")
                .font(.headline)
        }
    }

    private var casinoCarousel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Casinos")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(store.casinos) { casino in
                        NavigationLink {
                            CasinoView(casino: casino)
                        } label: {
                            CasinoCard(
                                casino: casino,
                                unlocked: store.user.level >= casino.unlockLevel
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(store.user.level < casino.unlockLevel)
                        .opacity(store.user.level >= casino.unlockLevel ? 1.0 : 0.45)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}
