import SwiftData
import SwiftUI

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?

    @State private var form = RoundFormState()

    private var activeGame: Game? {
        selectedGame ?? games.first
    }

    private var scorePreview: ScoreResult {
        ScoreCalculator.calculate(form.input)
    }

    private var navigationTitle: String {
        if let selectedRound {
            return "Omgang \(selectedRound.roundNumber)"
        }
        return "Registrering"
    }

    var body: some View {
        NavigationStack {
            Form {
                if let activeGame {
                    RoundDetailsSection(
                        game: activeGame,
                        input: $form.input,
                        onBidChanged: {
                            form.adjustForBid()
                        },
                        onDeclarerChanged: {
                            form.adjustDeclarerAndPartnerAfterDeclarerChange()
                        },
                        onPartnerChanged: {
                            form.adjustDeclarerAndPartnerAfterPartnerChange()
                        }
                    )

                    RoundActionsSection(
                        isEditing: selectedRound != nil,
                        canApprove: form.canApprove,
                        onApprove: {
                            approveRound(for: activeGame)
                        },
                        onDelete: {
                            if let selectedRound {
                                GameStore.delete(selectedRound, from: activeGame, in: modelContext)
                                resetForNextRound()
                            }
                        }
                    )

                    ScorePreviewSection(
                        game: activeGame,
                        scorePreview: scorePreview
                    )
                } else {
                    EmptyContentMessage(title: "Ingen spil", systemImage: "tablecells")
                }
            }
            .navigationTitle(navigationTitle)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                          systemImage: "plus",
                          accessibilityLabel: "Ny omgang"
                      ) {
                          resetForNextRound()
                      }
                    .disabled(activeGame == nil)
                }
            }
            .onAppear {
                ensureSelection()
                loadSelectedRoundOrDefaults()
            }
            .onChange(of: selectedRound?.id) {
                loadSelectedRoundOrDefaults()
            }
            .onChange(of: selectedGame?.id) {
                selectedRound = nil
                loadSelectedRoundOrDefaults()
            }
        }
    }

    private func ensureSelection() {
        if selectedGame == nil {
            selectedGame = games.first
        }
    }

    private func loadSelectedRoundOrDefaults() {
        if let selectedRound {
            form.load(selectedRound)
        } else {
            form.reset()
        }
    }

    private func approveRound(for game: Game) {
        let result = scorePreview

        if let selectedRound {
            form.apply(to: selectedRound, points: result.points)
        } else {
            let round = Round(
                roundNumber: GameStore.nextRoundNumber(for: game),
                declarer: form.input.declarer,
                partner: form.input.partner,
                bid: form.input.bid,
                DeclarerAlone: form.input.DeclarerAlone && form.input.bid.hasPartner,
                trumpDoubled: form.input.trumpDoubled,
                flipCount: form.input.flipCount,
                tricks: form.input.tricks,
                points: result.points,
                game: game
            )

            modelContext.insert(round)
            game.rounds.append(round)
        }

        GameStore.recalculateTotals(for: game)
        GameStore.save(modelContext)
        resetForNextRound()
    }

    private func resetForNextRound() {
        selectedRound = nil
        form.reset()
    }
}

private struct RoundFormState {
    var input = defaultInput
    private var baselineInput = defaultInput

    var canApprove: Bool {
        input != baselineInput
    }

    mutating func load(_ round: Round) {
        input = RoundInput(
            declarer: round.declarer,
            partner: round.partner,
            bid: round.bid,
            DeclarerAlone: round.DeclarerAlone,
            trumpDoubled: round.trumpDoubled,
            flipCount: round.flipCount,
            tricks: round.tricks
        )

        adjustForBid()
        baselineInput = input
    }

    mutating func reset() {
        input = Self.defaultInput
        adjustForBid()
        baselineInput = input
    }

    mutating func apply(to round: Round, points: [Int]) {
        round.declarer = input.declarer
        round.partner = input.partner
        round.bid = input.bid
        round.DeclarerAlone = input.DeclarerAlone && input.bid.hasPartner
        round.trumpDoubled = input.trumpDoubled
        round.flipCount = input.flipCount
        round.tricks = input.tricks
        round.setPoints(points)
    }

    mutating func adjustForBid() {
        if input.bid.hasPartner {
            if input.partner == input.declarer {
                input.partner = nextPlayer(after: input.declarer)
            }
        } else {
            input.DeclarerAlone = false
        }

        if input.bid.maximumAllowedTricks != nil {
            input.tricks = 0
        } else {
            input.tricks = input.bid.id + 6
        }
    }

    mutating func adjustDeclarerAndPartnerAfterDeclarerChange() {
        if input.bid.hasPartner, input.partner == input.declarer {
            input.partner = nextPlayer(after: input.declarer)
        }
    }

    mutating func adjustDeclarerAndPartnerAfterPartnerChange() {
        if input.bid.hasPartner, input.partner == input.declarer {
            input.partner = nextPlayer(after: input.partner)
        }
    }

    private func nextPlayer(after player: Int) -> Int {
        player == 5 ? 1 : player + 1
    }

    private static let defaultInput = RoundInput(
        declarer: 1,
        partner: 2,
        bid: .nine,
        DeclarerAlone: false,
        trumpDoubled: false,
        flipCount: 0,
        tricks: 9
    )
}

private struct RoundDetailsSection: View {
    let game: Game
    @Query(sort: \Player.name) private var players: [Player]

    @Binding var input: RoundInput
    let onBidChanged: () -> Void
    let onDeclarerChanged: () -> Void
    let onPartnerChanged: () -> Void

    var body: some View {
        Section("Omgang") {
            TotalsStrip(game: game, players: players)
            
            HStack {
                Picker("Melder", selection: $input.declarer) {
                    playerOptions
                }
                .pickerStyle(.menu)
                .onChange(of: input.declarer) {
                    onDeclarerChanged()
                }

                Picker("Makker", selection: $input.partner) {
                    playerOptions
                }
                .pickerStyle(.menu)
                .onChange(of: input.partner) {
                    onPartnerChanged()
                }
                .disabled(input.bid.maximumAllowedTricks != nil)
            }

            Picker("Melding", selection: $input.bid) {
                ForEach(Bid.allCases) { bid in
                    Text(bid.title).tag(bid)
                }
            }
            .onChange(of: input.bid) {
                onBidChanged()
            }

            HStack {
                Toggle("Klør", systemImage: "suit.club.fill", isOn: $input.trumpDoubled)
                    .toggleStyle(.button)
                    .tint(input.trumpDoubled ? .green : .gray)

                Toggle("Alene", systemImage: "person.2.slash.fill", isOn: $input.DeclarerAlone)
                    .toggleStyle(.button)
                    .tint(input.DeclarerAlone ? .red : .gray)

                Picker("Vip", selection: $input.flipCount) {
                    ForEach(0...3, id: \.self) { number in
                        Text("\(number)")
                    }
                }
                .pickerStyle(.menu)
                .tint(input.flipCount > 0 ? .blue : .gray)
            }
            .disabled(input.bid.maximumAllowedTricks != nil)

            Picker("Stik", selection: $input.tricks) {
                ForEach(0...13, id: \.self) { number in
                    Text("\(number) stik")
                }
            }
        }
    }

    private var playerOptions: some View {
        ForEach(1...5, id: \.self) { player in
            Text(game.name(for: player)).tag(player)
        }
    }
}

private struct RoundActionsSection: View {
    let isEditing: Bool
    let canApprove: Bool
    let onApprove: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Section {
            HStack {
                Button {
                    onApprove()
                } label: {
                    Label(isEditing ? "Opdater" : "Godkend", systemImage: "checkmark.circle")
                        .imageScale(.large)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .padding(.vertical, 4)
                .font(.headline)
                .disabled(!canApprove)

                if isEditing {
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Label("Slet", systemImage: "trash")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .padding(.vertical, 4)
                    .font(.headline)
                }
            }
        }
    }
}

private struct ScorePreviewSection: View {
    let game: Game
    let scorePreview: ScoreResult

    @Query(sort: \Player.name) private var players: [Player]

    var body: some View {
        Section("Point beregning") {
            ScoreColumns(names: game.playerNames, values: scorePreview.points, players: players)

            HStack(spacing: 40) {
                LabeledContent("Grundpoint", value: "\(scorePreview.basePoints)")
                LabeledContent("Multiplikator", value: "x\(scorePreview.multiplier)")
            }
            .font(.footnote)
        }
        .font(.subheadline)
    }
}

#Preview("ContentView - Registrering") {
    ContentView(selectedTab: .register)
        .modelContainer(PreviewData.container)
}
