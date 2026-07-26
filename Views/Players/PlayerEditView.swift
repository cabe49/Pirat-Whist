import SwiftUI
import SwiftData

struct PlayerEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let player: Player?

    @FocusState private var isFocused
    @State private var name: String
    @State private var email: String
    @State private var phone: String
    @State private var address: String
    @State private var isActive: Bool
    @State private var selectedColor: PlayerColor
    @State private var selectedSymbol: PlayerSymbol
    @State private var resultSheet: ResultSheetState?

    init(player: Player?) {
        self.player = player

        _name = State(initialValue: player?.name ?? "")
        _email = State(initialValue: player?.email ?? "")
        _phone = State(initialValue: player?.phone ?? "")
        _address = State(initialValue: player?.address ?? "")
        _isActive = State(initialValue: player?.isActive ?? true)
        _selectedColor = State(initialValue: player?.playerColor ?? .blue)
        _selectedSymbol = State(initialValue: player?.playerSymbol ?? .spade)
    }

    private var isNewPlayer: Bool {
        player == nil
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        Form {
            Section("Spiller") {
                TextField("Navn", text: $name)
                    .focused($isFocused)

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                TextField("Telefon", text: $phone)
                    .keyboardType(.phonePad)
                TextField("Adresse", text: $address, axis: .vertical)
                    .lineLimit(2...3)
            }
            .onAppear {
                        isFocused = true
                    }

            Section("Farve") {
                PlayerColorPicker(selectedColor: $selectedColor)
            }

            Section("Symbol") {
                PlayerSymbolPicker(selectedSymbol: $selectedSymbol)
            }
            
            if !isNewPlayer {
                Section {
                    Toggle("Aktiv spiller", isOn: $isActive)
                } footer: {
                    Text("Inaktive spillere bevares i historikken, men kan skjules ved oprettelse af nye spil.")
                }
            }
        }
        .navigationTitle(isNewPlayer ? "Ny spiller" : "Rediger spiller")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                ToolbarIconButton(
                    systemImage: "person.fill.xmark",
                    accessibilityLabel: "Annuller"
                ) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ToolbarIconButton(
                    systemImage: "person.fill.checkmark",
                    accessibilityLabel: "Gem"
                ) {
                    save()
                }
                .disabled(!canSave)
            }
            LogoToolbarItem()
        }
    }

    private func save() {
        do {
            if let player {
                PlayerManager.update(
                    player,
                    name: name,
                    email: email,
                    phone: phone,
                    address: address
                )
                player.playerColor = selectedColor
                player.playerSymbol = selectedSymbol
                player.isActive = isActive
                player.updatedAt = .now
            } else {
                let newPlayer = Player(
                    name: name,
                    email: email,
                    phone: phone,
                    address: address
                )

                newPlayer.playerColor = selectedColor
                newPlayer.playerSymbol = selectedSymbol
                modelContext.insert(newPlayer)
            }

            try modelContext.save()
            dismiss()
        } catch {
            resultSheet = .error(
                title: String(localized: "Rediger spiller"),
                message: String(localized: "Fejl rediger spiller: \(error.localizedDescription)")
            )
        }
    }
}

private struct PlayerColorPicker: View {
    @Binding var selectedColor: PlayerColor

    private let columns = [
        GridItem(.adaptive(minimum: 44), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(PlayerColor.allCases) { playerColor in
                PlayerColorButton(
                    playerColor: playerColor,
                    isSelected: selectedColor == playerColor
                ) {
                    selectedColor = playerColor
                }
            }
        }
        .padding(.vertical, 6)
    }
}

private struct PlayerColorButton: View {
    let playerColor: PlayerColor
    let isSelected: Bool
    let action: () -> Void

    private var strokeColor: Color {
        isSelected ? .primary : .clear
    }

    private var strokeWidth: CGFloat {
        isSelected ? 2 : 0
    }

    var body: some View {
        Button(action: action) {
            colorCircle
        }
        .buttonStyle(.plain)
        .accessibilityLabel(playerColor.name)
    }

    private var colorCircle: some View {
        Circle()
            .fill(playerColor.color)
            .frame(width: 36, height: 36)
            .overlay {
                selectionCheckmark
            }
            .overlay {
                Circle()
                    .stroke(strokeColor, lineWidth: strokeWidth)
            }
    }

    @ViewBuilder
    private var selectionCheckmark: some View {
        if isSelected {
            Image(systemName: "checkmark")
                .font(.headline)
                .foregroundStyle(.white)
        }
    }
}

private struct PlayerSymbolPicker: View {
    @Binding var selectedSymbol: PlayerSymbol

    private let columns = [
        GridItem(.adaptive(minimum: 44), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(PlayerSymbol.allCases, id: \.self) { symbol in
                PlayerSymbolButton(
                    symbol: symbol,
                    isSelected: selectedSymbol == symbol
                ) {
                    selectedSymbol = symbol
                }
            }
        }
        .padding(.vertical, 6)
    }
}

private struct PlayerSymbolButton: View {
    let symbol: PlayerSymbol
    let isSelected: Bool
    let action: () -> Void

    private var backgroundColor: Color {
        isSelected ? .secondary.opacity(0.2) : .clear
    }

    private var strokeColor: Color {
        isSelected ? .primary : .clear
    }

    var body: some View {
        Button(action: action) {
            Text(symbol.displayValue)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(
                    Circle().fill(backgroundColor)
                )
                .overlay(
                    Circle().stroke(strokeColor, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(symbol.name)
    }
}

#Preview("Rediger spiller") {
    NavigationStack {
        PlayerEditView(player: PreviewData.player)
    }
    .modelContainer(PreviewData.container)
}
