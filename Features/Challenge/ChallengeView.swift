//
//  ChallengeView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct ChallengeView: View {
    let decks: Int
    let speed: Double
    let durationSeconds: Int

    @EnvironmentObject var store: AppStore

    @State private var shoe: ShoeState
    @State private var runningCount: Int = 0
    @State private var shownCard: Card?
    @State private var secondsLeft: Int
    @State private var timer: Timer?

    init(decks: Int, speed: Double, durationSeconds: Int) {
        self.decks = decks
        self.speed = speed
        self.durationSeconds = durationSeconds
        let seed = UInt64(Date().timeIntervalSince1970)
        _shoe = State(initialValue: ShoeFactory.newShoe(decks: decks, penetration: 0.95, seed: seed))
        _secondsLeft = State(initialValue: durationSeconds)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Count Challenge").font(.title2)
            Text("Time: \(secondsLeft)s").foregroundStyle(.secondary)

            if let c = shownCard {
                CardChip(text: c.display)
                    .scaleEffect(1.2)
            } else {
                CardChip(text: " ")
                    .opacity(0.35)
            }

            VStack(spacing: 8) {
                Text("Running Count: \(runningCount)")
                    .font(.title3)

                HStack(spacing: 10) {
                    Button("+1") { runningCount += 1 }.buttonStyle(.borderedProminent)
                    Button("0") { }.buttonStyle(.bordered)
                    Button("-1") { runningCount -= 1 }.buttonStyle(.borderedProminent)
                }
                Text("Tap 0 if the card is 7, 8, or 9.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .onAppear { start() }
        .onDisappear { stop() }
    }

    private func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            secondsLeft -= 1
            if secondsLeft <= 0 {
                stop()
                store.addXP(80 + Int(speed * 20))
                store.addBankroll(25)
            }
        }

        Timer.scheduledTimer(withTimeInterval: 0.8 / speed, repeats: true) { t in
            if secondsLeft <= 0 { t.invalidate(); return }
            if shoe.index >= shoe.cards.count { t.invalidate(); return }
            shownCard = shoe.cards[shoe.index]
            shoe.index += 1
        }
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
    }
}
