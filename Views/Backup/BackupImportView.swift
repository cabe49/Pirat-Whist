import SwiftUI

struct BackupImportView: View {
    let info: BackupInfo
    let onImport: (RestoreMode) -> Void
    let onCancel: () -> Void
    
    @State private var selectedMode: RestoreMode = .mergeMissing
    @State private var showReplaceConfirmation = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    introduction
                    
                    backupContentsCard
                    
                    backupDetailsCard
                    
                    importModeSection
                    
                    importButton
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Importer backup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuller") {
                        onCancel()
                    }
                }
            }
            .alert(
                "Erstat alle data?",
                isPresented: $showReplaceConfirmation
            ) {
                Button("Erstat alle data", role: .destructive) {
                    onImport(.replaceAll)
                }
                
                Button("Annuller", role: .cancel) {}
            } message: {
                Text(
                    """
                    Alle nuværende spillere, spil og runder slettes og erstattes med indholdet fra denne backup.
                    
                    Denne handling kan ikke fortrydes.
                    """
                )
            }
        }
    }
    
    private var introduction: some View {
        VStack(spacing: 10) {
            Image(systemName: "archivebox.fill")
                .font(.system(size: 42))
                .foregroundStyle(.tint)
            
            Text("PiratWhist-backup")
                .font(.title2.bold())
            
            Text(
                """
                Du er ved at importere en backup.
                
                Kontrollér oplysningerne nedenfor, og vælg derefter, hvordan den skal importeres.
                """
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal)
    }
    
    private var backupContentsCard: some View {
        BackupCard {
            Text("Backupen indeholder")
                .font(.headline)
            
            BackupCountRow(
                title: "Spillere",
                value: info.playerCount,
                systemImage: "person.2.fill"
            )
            
            Divider()
            
            BackupCountRow(
                title: "Spil",
                value: info.gameCount,
                systemImage: "rectangle.stack.fill"
            )
            
            Divider()
            
            BackupCountRow(
                title: "Runder",
                value: info.roundCount,
                systemImage: "suit.club.fill"
            )
        }
    }
    
    private var backupDetailsCard: some View {
        BackupCard {
            Text("Oplysninger")
                .font(.headline)
            
            BackupDetailRow(
                title: "Oprettet",
                value: formattedDate(info.exportedAt)
            )
            
            if let oldestGameDate = info.oldestGameDate,
               let newestGameDate = info.newestGameDate {
                Divider()
                
                BackupDetailRow(
                    title: "Spilperiode",
                    value: formattedPeriod(
                        from: oldestGameDate,
                        to: newestGameDate
                    )
                )
            }
            
            if !info.appVersion.isEmpty {
                Divider()
                
                BackupDetailRow(
                    title: "Appversion",
                    value: info.appVersion
                )
            }
            
            if let deviceName = info.deviceName,
               !deviceName.isEmpty {
                Divider()
                
                BackupDetailRow(
                    title: "Oprettet på",
                    value: deviceName
                )
            }
        }
    }
    
    private var importModeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hvordan vil du importere?")
                .font(.headline)
                .padding(.horizontal, 4)
            
            ImportModeCard(
                title: String(localized: "Flet med eksisterende data"),
                description: String(localized:
                    "Tilføjer kun spillere, spil og runder, som ikke allerede findes. Dine nuværende data bevares."),
                systemImage: "arrow.triangle.merge",
                isSelected: selectedMode == .mergeMissing
            ) {
                selectedMode = .mergeMissing
            }
            
            ImportModeCard(
                title: String(localized: "Erstat alle data"),
                description: String(localized:
                    "Sletter alle nuværende spillere, spil og runder og erstatter dem med denne backup."),
                systemImage: "arrow.clockwise",
                isSelected: selectedMode == .replaceAll,
                isDestructive: true
            ) {
                selectedMode = .replaceAll
            }
        }
    }
    
    private var importButton: some View {
        Button {
            switch selectedMode {
            case .mergeMissing:
                onImport(.mergeMissing)
                
            case .replaceAll:
                showReplaceConfirmation = true
            }
        } label: {
            Label(
                selectedMode == .mergeMissing
                ? String(localized: "Flet data")
                : String(localized: "Erstat alle data"),
                systemImage: "square.and.arrow.down"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(
            selectedMode == .replaceAll
            ? .red
            : .accentColor
        )
        .controlSize(.large)
    }
    
    private func formattedDate(_ date: Date) -> String {
        date.formatted(
            date: .long,
            time: .shortened
        )
    }
    
    private func formattedPeriod(
        from startDate: Date,
        to endDate: Date
    ) -> String {
        let start = startDate.formatted(
            date: .abbreviated,
            time: .omitted
        )
        
        let end = endDate.formatted(
            date: .abbreviated,
            time: .omitted
        )
        
        return "\(start) – \(end)"
    }
    
    private struct BackupCountRow: View {
        let title: String
        let value: Int
        let systemImage: String
        
        var body: some View {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .frame(width: 28)
                    .foregroundStyle(.tint)
                
                Text(title)
                
                Spacer()
                
                Text(value, format: .number)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
        }
    }
    
    private struct BackupDetailRow: View {
        let title: String
        let value: String
        
        var body: some View {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .foregroundStyle(.secondary)
                
                Spacer(minLength: 24)
                
                Text(value)
                    .multilineTextAlignment(.trailing)
            }
            .font(.subheadline)
        }
    }
    
    private struct ImportModeCard: View {
        let title: String
        let description: String
        let systemImage: String
        let isSelected: Bool
        var isDestructive = false
        let action: () -> Void
        
        var body: some View {
            Button(action: action) {
                HStack(alignment: .top, spacing: 14) {
                    Image(
                        systemName: isSelected
                        ? "checkmark.circle.fill"
                        : "circle"
                    )
                    .font(.title3)
                    .foregroundStyle(selectionColor)
                    
                    Image(systemName: systemImage)
                        .font(.title3)
                        .frame(width: 26)
                        .foregroundStyle(
                            isDestructive ? .red : .primary
                        )
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(
                                isDestructive ? .red : .primary
                            )
                        
                        Text(description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    
                    Spacer(minLength: 0)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isSelected
                            ? selectionColor
                            : Color.clear,
                            lineWidth: 2
                        )
                }
            }
            .buttonStyle(.plain)
        }
        
        private var selectionColor: Color {
            if isSelected && isDestructive {
                return .red
            }
            
            return isSelected ? .accentColor : .secondary
        }
    }
    
    struct BackupCard<Content: View>: View {
        
        @ViewBuilder
        let content: Content
        
        var body: some View {
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
        }
    }
}
