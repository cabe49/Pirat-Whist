import SwiftData
import SwiftUI

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Game.createdAt, order: .reverse) private var games: [Game]
    @Query(sort: \Player.name) private var players: [Player]
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    @Binding var selectedTab: MainTab

    @State private var form = RoundFormState()
    @State private var showDeleteConfirmation = false
    
    private var activeGame: Game? {
        selectedGame ?? games.first
    }

    private var scorePreview: ScoreResult {
        ScoreCalculator.calculate(form.input)
    }

    private var navigationTitle: String {
        if let selectedRound {
            return "Runde \(selectedRound.roundNumber)"
        }
        return "Ny runde"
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
                        },
                        onBack: {
                            selectedRound = nil
                            resetForNextRound()
                            selectedTab = .rounds
                        }
                    )

                    ScorePreviewSection(
                        game: activeGame,
                        scorePreview: scorePreview
                    )
                    
                    RoundActionsSection(
                        isEditing: selectedRound != nil,
                        canApprove: form.canApprove,
                        onApprove: {
                            approveRound(for: activeGame)
                        },
                        onDelete: {
                            requestDeleteSelectedRound()
                        }
                    )
                } else {
                    EmptyContentMessage(title: String(localized: "Ingen spil"), systemImage: "tablecells")
                }
            }
            .navigationTitle(navigationTitle)
            .toolbar {
                LogoToolbarItem()
                if selectedRound != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            selectedRound = nil
                            selectedTab = .rounds
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                    }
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
        .listRowSpacing(0)
        .alert(
            "Slet runde?",
            isPresented: $showDeleteConfirmation,
        ) {
            Button("Slet runde", role: .destructive) {
                if let activeGame {
                    deleteSelectedRound(from: activeGame)
                }
            }

            Button("Annuller", role: .cancel) {
                showDeleteConfirmation = false
            }
        } message: {
            Text("Runden bliver slettet permanent.")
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
        guard let declarer = form.input.declarer else { return }

        let partner = form.input.partner ?? 0
    
        let result = scorePreview

        if let selectedRound {
            form.apply(
                to: selectedRound,
                declarer: declarer,
                partner: partner,
                points: result.points
            )
        } else {
            _ = GameManager.createRound(
                in: game,
                declarer: declarer,
                partner: partner,
                bid: form.input.bid,
                declarerAlone: form.input.declarerAlone,
                trumpDoubled: form.input.trumpDoubled,
                flipCount: form.input.flipCount,
                tricks: form.input.tricks,
                points: result.points,
                modelContext: modelContext
            )
        }

        let wasEditing = selectedRound != nil

        GameManager.recalculateTotals(for: game)
        GameManager.save(modelContext)

        if wasEditing {
            selectedRound = nil
            resetForNextRound()
            selectedTab = .rounds
        } else {
            resetForNextRound()
        }
    }

    private func resetForNextRound() {
        selectedRound = nil
        form.reset()
    }
  
    private func requestDeleteSelectedRound() {
        guard let activeGame,
              selectedRound != nil else {
            return
        }

        if AppSettings.shared.confirmDeletion {
            showDeleteConfirmation = true
        } else {
            deleteSelectedRound(from: activeGame)
        }
    }
    
    private func deleteSelectedRound(from game: Game) {
        guard let round = selectedRound else { return }
        
        GameManager.delete(round, from: game, in: modelContext)
        GameManager.recalculateTotals(for: game)
        GameManager.save(modelContext)
        
        selectedRound = nil
        form.reset()
        selectedTab = .rounds
    }
}

private struct RoundFormState {
    var input = defaultInput
    private var baselineInput = defaultInput
    
    var canApprove: Bool {
        guard input != baselineInput else { return false }
        guard input.declarer != nil else { return false }

        return true
    }
    
    mutating func load(_ round: Round) {
        input = RoundInput(
            declarer: round.declarer,
            partner: round.partner,
            bid: round.bid,
            declarerAlone: round.declarerAlone,
            trumpDoubled: round.trumpDoubled,
            flipCount: round.flipCount,
            tricks: round.tricks
        )
        
        baselineInput = input
    }
    
    mutating func reset() {
        input = Self.defaultInput
        adjustForBid()
        baselineInput = input
    }
    
    mutating func apply(
        to round: Round,
        declarer: Int,
        partner: Int,
        points: [Int]
    ) {
        round.declarer = declarer
        round.partner = partner
        round.bid = input.bid
        round.declarerAlone = input.declarerAlone && input.bid.hasPartner
        round.trumpDoubled = input.trumpDoubled
        round.flipCount = input.flipCount
        round.tricks = input.tricks
        round.setPoints(points)
    }
    
    mutating func adjustForBid() {
        if input.bid.hasPartner {
            if let declarer = input.declarer,
               let partner = input.partner,
               partner == declarer {
                input.partner = nextPlayer(after: declarer)
            }
        } else {
            input.declarerAlone = false
            input.partner = nil
        }

        if input.bid.maximumAllowedTricks != nil {
            input.tricks = 0
            input.declarerAlone = false
            input.trumpDoubled = false
            input.flipCount = 0
        } else {
            input.tricks = input.bid.id + 6
        }
    }

    mutating func adjustDeclarerAndPartnerAfterDeclarerChange() {
        guard input.bid.hasPartner,
              let declarer = input.declarer,
              let partner = input.partner,
              partner == declarer else {
            return
        }

        input.partner = nextPlayer(after: declarer)
    }

    mutating func adjustDeclarerAndPartnerAfterPartnerChange() {
        guard input.bid.hasPartner,
              let declarer = input.declarer,
              let partner = input.partner,
              partner == declarer else {
            return
        }

        input.partner = nextPlayer(after: partner)
    }
    private func nextPlayer(after player: Int) -> Int {
        player == 5 ? 1 : player + 1
    }
    
    private static let defaultInput = RoundInput(
        declarer: nil,
        partner: nil,
        bid: .nine,
        declarerAlone: false,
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
    let onBack: () -> Void
    
    var body: some View {

        TotalsStrip(game: game, players: players)
        
        VStack(spacing: 40) {
            
            HStack {
                Picker("Melder", selection: $input.declarer) {
                    Text("Ingen").tag(Optional<Int>.none)
                    
                    ForEach(1...5, id: \.self) { player in
                        Text(game.name(for: player)).tag(Optional(player))
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: input.declarer) { _, _ in
                    DispatchQueue.main.async {
                        onDeclarerChanged()
                    }
                }
                Picker("Makker", selection: $input.partner) {
                    Text("Ingen").tag(Optional<Int>.none)
                    
                    ForEach(1...5, id: \.self) { player in
                        Text(game.name(for: player)).tag(Optional(player))
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: input.partner) { _, _ in
                    DispatchQueue.main.async {
                        onDeclarerChanged()
                    }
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
                Button {
                    input.trumpDoubled.toggle()
                } label: {
                    Text("Klør")
                    
                    Image(systemName: "suit.club.fill")
                        .font(.title3)
                        .frame(maxWidth: 40)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    input.trumpDoubled
                                    ? .accentColor
                                    : Color(.systemGray6)
                                )
                        )
                        .foregroundStyle(
                            input.trumpDoubled ? .white : .primary
                        )
                }
                
                Button {
                    input.declarerAlone.toggle()
                } label: {
                    Text("Pas")
                    
                    Image(systemName: "person.2.slash.fill")
                        .font(.footnote)
                        .frame(maxWidth: 40)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    input.declarerAlone
                                    ? .accentColor
                                    : Color(.systemGray6)
                                )
                        )
                        .foregroundStyle(
                            input.declarerAlone ? .white : .primary
                        )
                }
                
                HStack(spacing: 2) {
                    Text("Vip")
                    
                    ForEach(0...3, id: \.self) { value in
                        let isSelected = input.flipCount == value
                        
                        Button {
                            input.flipCount = value
                        } label: {
                            Text("\(value)")
                                .font(
                                    .subheadline.weight(
                                        isSelected ? .bold : .regular
                                    )
                                )
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(
                                            isSelected
                                            ? Color.accentColor
                                            : Color(.systemGray6)
                                        )
                                )
                                .foregroundStyle(
                                    isSelected ? .white : .primary
                                )
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(controlsAreDisabled)
            .opacity(controlsAreDisabled ? 0.35 : 1)
            .overlay {
                if controlsAreDisabled {
                    Color.primary
                        .opacity(0.001)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            // Opsnapper bevidst trykket
                        }
                }
            }
        }
//        
        Picker("Stik", selection: $input.tricks) {
            ForEach(0...13, id: \.self) { number in
                Text("\(number) stik")
            }
        }
    }
    
    private var playerOptions: some View {
        ForEach(1...5, id: \.self) { player in
            Text(game.name(for: player)).tag(player)
        }
    }
    
    private var controlsAreDisabled: Bool {
        input.bid.maximumAllowedTricks != nil ||
        input.declarer == nil
    }
}

private struct RoundActionsSection: View {
    let isEditing: Bool
    let canApprove: Bool
    let onApprove: () -> Void
    let onDelete: () -> Void

    var body: some View {
            HStack(spacing: 12) {
                Button {
                    onApprove()
                } label: {
                    Label(isEditing ? "Opdater" : "Godkend", systemImage: "checkmark.circle")
                        .imageScale(.large)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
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
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .padding(.vertical, 4)
                    .font(.headline)
                }
            }
    }

}

private struct ScorePreviewSection: View {
    let game: Game
    let scorePreview: ScoreResult

    @Query(sort: \Player.name) private var players: [Player]

    var body: some View {
        Section("Rundens point") {
            HStack(spacing: 40) {
                LabeledContent("Grundpoint", value: "\(scorePreview.basePoints)")
                LabeledContent("Multiplikator", value: "x \(scorePreview.multiplier)")
            }
            ScoreColumns(names: game.playerNames, values: scorePreview.points, players: players)

            .font(.footnote)
        }
        .font(.subheadline)
    }
}

#Preview("ContentView - Registrering") {
    ContentView(selectedTab: .register)
        .modelContainer(PreviewData.container)
}

