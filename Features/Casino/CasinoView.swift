//
//  CasinoView.swift
//  BlackjackTrainerApp
//
//  Created by Jacob Harleton on 2/20/26.
//

import SwiftUI

struct CasinoView: View {
    @EnvironmentObject var store: AppStore
    let casino: Casino

    @State private var tables: [TableSummary] = []

    var body: some View {
        List {
            Section {
                Text("Theme: \(casino.theme)")
                Text("Rule quality: \(Int(casino.ruleQuality * 100))")
            }

            Section("Tables") {
                ForEach(tables) { t in
                    NavigationLink {
                        TableView(table: t, casino: casino)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(t.tableName).font(.headline)
                                Spacer()
                                Text("\(t.seatsAvailable) seats")
                                    .foregroundStyle(t.seatsAvailable > 0 ? .primary : .secondary)
                            }
                            Text(ruleLine(t.rules))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Button("Refresh availability") {
                    regenerateTables()
                }
            }
        }
        .navigationTitle(casino.name)
        .onAppear { regenerateTables() }
    }

    private func regenerateTables() {
        // deterministic based on date + casino id + user level
        let daySeed = UInt64(Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1)
        var rng = SeededRNG(seed: daySeed ^ UInt64(casino.id.hashValue) ^ UInt64(store.user.level * 997))

        let count = rng.nextInt(casino.tableCountRange.upperBound - casino.tableCountRange.lowerBound + 1) + casino.tableCountRange.lowerBound
        var newTables: [TableSummary] = []
        newTables.reserveCapacity(count)

        for i in 1...count {
            let seatsTotal = [5, 6, 7].randomElement() ?? 6
            let seatsTaken = rng.nextInt(seatsTotal + 1)

            var rules = TableRules.standard6D_S17
            // quality affects penetration and whether surrender is offered
            let q = casino.ruleQuality
            rules.penetration = 0.65 + (q * 0.2)
            rules.lateSurrender = q > 0.60
            rules.dealerRule = (q > 0.70 ? .standsSoft17 : .hitsSoft17)
            rules.maxBet = 200 + Int(q * 800)

            let t = TableSummary(
                id: "\(casino.id)_\(i)",
                tableName: "Table \(i)",
                seatsTotal: seatsTotal,
                seatsTaken: seatsTaken,
                rules: rules,
                heatSensitivity: 0.4 + (1.0 - q) * 0.5
            )
            newTables.append(t)
        }

        tables = newTables
    }

    private func ruleLine(_ r: TableRules) -> String {
        let s17 = (r.dealerRule == .standsSoft17) ? "S17" : "H17"
        let ls = r.lateSurrender ? "LS" : "No LS"
        let das = r.doubleAfterSplit ? "DAS" : "No DAS"
        return "\(r.decks)D, \(Int(r.penetration * 100))% pen, \(s17), \(das), \(ls), BJ \(r.blackjackPayout == .threeToTwo ? "3:2" : "6:5"), $\(r.minBet)-$\(r.maxBet)"
    }
}
