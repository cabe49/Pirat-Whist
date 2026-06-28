import SwiftUI
import SwiftData

struct PlayerEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let player: Player?

    @State private var name: String
    @State private var email: String
    @State private var phone: String
    @State private var isActive: Bool
    @State private var selectedColor: PlayerColor

    init(player: Player?) {
        self.player = player

        _name = State(initialValue: player?.name ?? "")
        _email = State(initialValue: player?.email ?? "")
        _phone = State(initialValue: player?.phone ?? "")
        _isActive = State(initialValue: player?.isActive ?? true)
        _selectedColor = State(initialValue: player?.playerColor ?? .blue)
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

                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                TextField("Telefon", text: $phone)
                    .keyboardType(.phonePad)
            }

            Section("Farve") {
                PlayerColorPicker(selectedColor: $selectedColor)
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
                    systemImage: "xmark",
                    accessibilityLabel: "Annuller"
                ) {
                    dismiss()
                }
            }

                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "person.checkmark.and.xmark",
                        accessibilityLabel: "Gem"
                    ) {
                        save()
                    }
                    .disabled(!canSave)
            }
        }
    }

    private func save() {
        do {
            if let player {
                PlayerManager.update(
                    player,
                    name: name,
                    email: email,
                    phone: phone
                )

                player.isActive = isActive
                player.playerColor = selectedColor
                player.updatedAt = .now
            } else {
                let newPlayer = Player(
                    name: name,
                    email: email,
                    phone: phone
                )

                newPlayer.playerColor = selectedColor

                modelContext.insert(newPlayer)
            }

            try modelContext.save()
            dismiss()
        } catch {
            print("Kunne ikke gemme spiller:", error)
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
