//
//  ChallengeSetupView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct ChallengeSetupView: View {
    @State private var speed: Double = 1.0
    @State private var durationSeconds: Double = 20
    @State private var decks: Int = 1

    var body: some View {
        Form {
            Section("Difficulty") {
                Stepper("Decks: \(decks)", value: $decks, in: 1...8)
                Slider(value: $speed, in: 0.5...3.0, step: 0.25) {
                    Text("Speed")
                }
                Text("Speed: \(String(format: "%.2f", speed))x")
                Slider(value: $durationSeconds, in: 10...120, step: 5) {
                    Text("Duration")
                }
                Text("Duration: \(Int(durationSeconds))s")
            }

            NavigationLink("Start Challenge") {
                ChallengeView(decks: decks, speed: speed, durationSeconds: Int(durationSeconds))
            }
        }
        .navigationTitle("Challenge")
    }
}
