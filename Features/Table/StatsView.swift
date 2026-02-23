//
//  StatsView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct StatsView: View {
    let game: TableGame

    var body: some View {
        NavigationStack {
            List {
                Section("Current") {
                    Text("Running Count: \(game.state.runningCount)")
                    Text("True Count: \(game.trueCount)")
                    Text(String(format: "Decks remaining: %.2f", game.state.shoe.decksRemainingApprox))
                }

                Section("EV and odds") {
                    Text("Monte Carlo EV engine is scaffolded and ready.")
                    Text("If you want, I’ll paste the full simulator file next and wire live EV results here.")
                }
            }
            .navigationTitle("Stats")
        }
    }
}
