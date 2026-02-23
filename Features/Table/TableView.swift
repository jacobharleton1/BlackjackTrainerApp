//
//  TableView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct TableView: View {
    @EnvironmentObject private var appStore: AppStore
    @Environment(\.strategyStore) private var strategyStore

    @StateObject private var game: TableGame

    // UI
    @State private var isCountVisible: Bool = true
    @State private var isSuggestionVisible: Bool = false
    @State private var lastSuggestion: Suggestion?
    @State private var lastInsurance: InsuranceCell?

    // Accuracy tracking for this round
    @State private var decisionsThisRound: Int = 0
    @State private var correctThisRound: Int = 0

    // MARK: - Init
    init(table: TableSummary) {
        _game = StateObject(wrappedValue: TableGame(table: table))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                header

                tableSurface

                if isCountVisible {
                    countBar
                }

                suggestionPanel

                actionBar

                Spacer(minLength: 8)
            }
            .padding()

            if game.uiState.shouldShowInsurancePrompt {
                insuranceOverlay
            }

            if game.uiState.isRoundOver {
                roundOverOverlay
            }
        }
        .onAppear {
            refreshSuggestionIfNeeded()
        }
        .onChange(of: game.uiState.phase) { _ in
            // Reset per-round accuracy when a new round starts
            if game.uiState.phase == .betting {
                decisionsThisRound = 0
                correctThisRound = 0
                isSuggestionVisible = false
                lastSuggestion = nil
            }
            refreshSuggestionIfNeeded()
        }
        .onChange(of: game.uiState.playerCards) { _ in
            refreshSuggestionIfNeeded()
        }
        .onChange(of: game.uiState.dealerUpcard) { _ in
            refreshSuggestionIfNeeded()
        }
        .onChange(of: game.uiState.trueCount) { _ in
            refreshSuggestionIfNeeded()
        }
    }
}

// MARK: - Subviews
private extension TableView {
    var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(game.uiState.tableName)
                    .font(.title2).bold()

                Text(game.uiState.rulesText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                Text("Bankroll")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("$\(appStore.user.bankroll)")
                    .font(.headline)

                Button(isCountVisible ? "Hide Count" : "Show Count") {
                    isCountVisible.toggle()
                }
                .font(.caption)
            }
        }
    }

    var tableSurface: some View {
        VStack(spacing: 10) {
            // Dealer
            VStack(alignment: .leading, spacing: 6) {
                Text("Dealer")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    ForEach(game.uiState.dealerCards, id: \.id) { c in
                        CardChip(text: c.label)
                    }
                }
            }

            Divider().opacity(0.3)

            // Player
            VStack(alignment: .leading, spacing: 6) {
                Text("You")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    ForEach(game.uiState.playerCards, id: \.id) { c in
                        CardChip(text: c.label)
                    }
                }

                HStack(spacing: 10) {
                    Text("Total: \(game.uiState.playerTotalText)")
                        .font(.subheadline).bold()

                    if game.uiState.isSoft {
                        Text("Soft")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(RoundedRectangle(cornerRadius: 10).opacity(0.15))
                    }

                    Spacer()

                    Text("Bet: \(game.uiState.betText)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).opacity(0.12))
    }

    var countBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Running Count: \(game.uiState.runningCount)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("True Count: \(game.uiState.trueCount)")
                    .font(.headline)
            }

            Spacer()

            Text("Decks: \(game.uiState.decks)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).opacity(0.10))
    }

    var suggestionPanel: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Suggested Action")
                    .font(.headline)

                Spacer()

                Button(isSuggestionVisible ? "Hide" : "Show") {
                    isSuggestionVisible.toggle()
                    refreshSuggestionIfNeeded(force: true)
                }
                .font(.subheadline)
            }

            if isSuggestionVisible {
                if let s = lastSuggestion {
                    HStack(alignment: .center, spacing: 12) {
                        PrimaryCard(title: "Best", value: s.action.rawValue.uppercased())
                        PrimaryCard(title: "Win", value: pct(s.win))
                        PrimaryCard(title: "Push", value: pct(s.push))
                        PrimaryCard(title: "Loss", value: pct(s.loss))
                    }

                    HStack {
                        Text("Round accuracy: \(correctThisRound)/\(decisionsThisRound)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    Text(strategyStore == nil ? "Strategy tables not loaded." : "No match found for this hand state.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 18).opacity(0.10))
    }

    var actionBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                actionButton("Hit", enabled: game.uiState.legalActions.contains(.hit)) {
                    takeAction(.hit)
                }
                actionButton("Stand", enabled: game.uiState.legalActions.contains(.stand)) {
                    takeAction(.stand)
                }
                actionButton("Double", enabled: game.uiState.legalActions.contains(.double)) {
                    takeAction(.double)
                }
            }

            HStack(spacing: 10) {
                actionButton("Split", enabled: game.uiState.legalActions.contains(.split)) {
                    takeAction(.split)
                }
                actionButton("Surrender", enabled: game.uiState.legalActions.contains(.surrender)) {
                    takeAction(.surrender)
                }
                Button("New Round") {
                    game.startNextRound()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    var insuranceOverlay: some View {
        VStack(spacing: 14) {
            Text("Insurance?")
                .font(.title3).bold()

            Text("Dealer shows an Ace. Insurance pays 2:1 if dealer has blackjack.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let ins = lastInsurance {
                Text("Suggestion: \(ins.take ? "TAKE" : "SKIP")  |  Win: \(pct(ins.win))  Loss: \(pct(ins.loss))")
                    .font(.subheadline)
            }

            HStack(spacing: 12) {
                Button("Skip") {
                    game.chooseInsurance(take: false)
                }
                .buttonStyle(.bordered)

                Button("Take") {
                    game.chooseInsurance(take: true)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: 420)
        .background(RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial))
        .padding()
        .onAppear {
            refreshInsuranceSuggestion()
        }
    }

    var roundOverOverlay: some View {
        VStack(spacing: 14) {
            Text(game.uiState.roundResultTitle)
                .font(.title3).bold()

            Text(game.uiState.roundResultSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button("Next Round") {
                    game.startNextRound()
                }
                .buttonStyle(.borderedProminent)

                Button("Back to Casino") {
                    game.leaveTable()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .frame(maxWidth: 420)
        .background(RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial))
        .padding()
    }

    func actionButton(_ title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .frame(maxWidth: .infinity)
            .buttonStyle(.borderedProminent)
            .disabled(!enabled)
            .opacity(enabled ? 1.0 : 0.45)
    }
}

// MARK: - Logic
private extension TableView {
    func takeAction(_ action: BlackjackAction) {
        // Update accuracy if suggestion is visible and exists
        if isSuggestionVisible, let suggestion = lastSuggestion {
            decisionsThisRound += 1
            if action.matchesSuggested(suggestion.action) {
                correctThisRound += 1
            }
        }

        game.playerAction(action)
        refreshSuggestionIfNeeded()
    }

    func refreshSuggestionIfNeeded(force: Bool = false) {
        guard isSuggestionVisible || force else { return }
        guard let strategyStore else { return }

        let playerKey = game.uiState.strategyPlayerKey
        let dealerUp = game.uiState.strategyDealerUpKey
        let rules = game.uiState.strategyRules
        let tc = game.uiState.trueCount

        lastSuggestion = strategyStore.suggestion(
            decks: rules.decks,
            dealerRule: rules.dealerRule,
            payout: rules.payout,
            tc: tc,
            playerKey: playerKey,
            dealerUp: dealerUp
        )
    }

    func refreshInsuranceSuggestion() {
        guard let strategyStore else { return }
        let rules = game.uiState.strategyRules
        let tc = game.uiState.trueCount
        lastInsurance = strategyStore.insuranceDecision(
            decks: rules.decks,
            dealerRule: rules.dealerRule,
            payout: rules.payout,
            tc: tc
        )
    }

    func pct(_ x: Double) -> String {
        let v = Int((x * 100.0).rounded())
        return "\(v)%"
    }
}

// MARK: - Action mapping helpers
private extension BlackjackAction {
    func matchesSuggested(_ suggested: SuggestedAction) -> Bool {
        switch (self, suggested) {
        case (.hit, .hit), (.stand, .stand), (.double, .double), (.split, .split), (.surrender, .surrender):
            return true
        default:
            return false
        }
    }
}
