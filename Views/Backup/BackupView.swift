import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import UniformTypeIdentifiers

struct BackupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var backupImportManager: BackupImportManager
    
    @Binding var selectedGame: Game?
    @Binding var selectedRound: Round?
    
    @State private var resultSheet: ResultSheetState?
    @State private var showRestoreConfirmation = false
    @State private var isRestoring = false
    @State private var exportItem: ExportItem?
    @State private var showImporter = false
    @State private var pendingBackupInfo: BackupInfo?
    @State private var localBackupInfo: BackupInfo?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                StatisticsCard {
                    Label("Status seneste backup", systemImage: "info.circle.fill")
                        .font(.headline)
                    Divider()
                    if let info = localBackupInfo {
                        LabeledContent("Backup") {
                            Text(info.exportedAt.formatted())
                        }
                        LabeledContent("Spillere") {
                            Text("\(info.playerCount)")
                        }
                        LabeledContent("Spil") {
                            Text("\(info.gameCount)")
                        }
                        LabeledContent("Runder") {
                            Text("\(info.roundCount)")
                        }
                    } else {
                        Text("Der findes endnu ingen lokal backup.")
                            .foregroundStyle(.secondary)
                    }
                }
                VStack(spacing: 20) {
                    StatisticsCard {
                        Label("Lokal backup", systemImage: "archivebox.fill")
                            .font(.headline)
                        Text("Opret eller gendan en backup, som gemmes på denne enhed.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Divider()

                        VStack(spacing: 12) {
                            Button {
                                createLocalBackup()
                            } label: {
                                Label("Opret lokal backup", systemImage: "archivebox.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            
                            Button {
                                loadLocalBackupInfo()
                                showRestoreConfirmation = true
                                pendingBackupInfo = nil
                            } label: {
                                Label(
                                    "Gendan lokal backup",
                                    systemImage: "arrow.clockwise.circle.fill"
                                )
                            }
                            .buttonStyle(.bordered)
                        }
                        .buttonStyle(.bordered)
                        .disabled(isRestoring)
                    }

                    StatisticsCard {
                        Label("Backupfil", systemImage: "externaldrive.fill")
                            .font(.headline)
                        Text("Gem en backupfil i Filer, del den eller importér den på en anden enhed.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Divider()

                        VStack(spacing: 12) {
                            Button {
                                exportBackupFile()
                            } label: {
                                Label(
                                    "Eksporter backupfil",
                                    systemImage: "square.and.arrow.up"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            
                            Button {
                                loadLocalBackupInfo()
                                showImporter = true
                                
                            } label: {
                                Label(
                                    "Importer backupfil",
                                    systemImage: "square.and.arrow.down"
                                )
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(isRestoring)
                    }

                    if isRestoring {
                        StatisticsCard {
                            HStack(spacing: 12) {
                                ProgressView()
                                Text("Importerer backup...")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Backup")
            .toolbar {
                LogoToolbarItem()
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.backward")
                    }
                }
            }
            
            .task {
                loadLocalBackupInfo()
            }
            .alert(
                "Importer backup?",
                isPresented: $showRestoreConfirmation
            ) {
                Button("Importer backup", role: .destructive) {
                    restoreLocalBackup()
                }

                Button("Annuller", role: .cancel) {}
            } message: {
                if let info = localBackupInfo {
                    Text("""
                        Du er ved at importere en PiratWhist-backup.

                        Oprettet:
                        \(formattedDate(info.exportedAt))

                        Spillere: \(info.playerCount)
                        Spil: \(info.gameCount)
                        Runder: \(info.roundCount)

                        Alle eksisterende data bliver erstattet.
                        """)
                } else {
                    Text("""
                        Oplysningerne om den lokale backup kunne ikke læses.

                        Kontrollér, at der findes en lokal backup, før du fortsætter.
                        """)
                }
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [BackupConstants.utType],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else {
                    return
                }

                do {
                    try backupImportManager.prepareImport(from: url)
                } catch {
                    resultSheet = .error(
                        title: "Backupfilen kunne ikke læses",
                        error: error
                    )
                }

            case .failure(let error):
                resultSheet = .error(
                    title: "Kunne ikke åbne backup",
                    error: error
                )
            }
        }

        .sheet(item: $pendingBackupInfo) { info in
            BackupImportView(
                info: info,
                onImport: { mode in
                    pendingBackupInfo = nil
                    importBackup(
                        from: info.url,
                        mode: mode
                    )
                },
                onCancel: {
                    pendingBackupInfo = nil
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .interactiveDismissDisabled()
        }
        .sheet(item: $exportItem) { item in
            BackupShareSheet(activityItems: [item.url]) {
                exportItem = nil
            }
        }
        .resultSheet($resultSheet)
    }

    private struct ExportItem: Identifiable {
        let id = UUID()
        let url: URL
    }
    
    private func createLocalBackup() {
        do {
            _ = try exportJSONBackup(modelContext: modelContext)
            resultSheet = .success(
                title: String(localized: "Backup oprettet"),
                message: String(localized: "Din lokale backup er nu opdateret.")
            )
            loadLocalBackupInfo()
        } catch {
            resultSheet = .error(
                title: String(localized: "Opret lokal backup"),
                message: String(localized: "Fejl ved opret lokal backup: \(error.localizedDescription)")
            )
        }
    }
    
    private func loadLocalBackupInfo() {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "\(BackupConstants.backupPrefix).\(BackupConstants.fileExtension)"
            )

        do {
            localBackupInfo = try readBackupInfo(from: url)
        } catch {
            localBackupInfo = nil
        }
    }

    @MainActor
    private func restoreLocalBackup() {
        isRestoring = true

        let selectedGameID = selectedGame?.id

        // Vigtigt: slip referencerne til objekter, der nu skal slettes
        selectedGame = nil
        selectedRound = nil

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "\(BackupConstants.backupPrefix).\(BackupConstants.fileExtension)"
            )

        Task { @MainActor in
            do {
                let validation = try loadAndValidateBackup(from: url)
                _ = validation.backup

                try importJSONBackup(
                    from: url,
                    modelContext: modelContext,
                    mode: .replaceAll
                )

                try modelContext.save()

                // Hent den NYE SwiftData-instans efter importen
                if let selectedGameID {
                    let descriptor = FetchDescriptor<Game>(
                        predicate: #Predicate<Game> { game in
                            game.id == selectedGameID
                        }
                    )

                    selectedGame = try modelContext.fetch(descriptor).first
                }

                // Fallback, hvis det tidligere valgte spil ikke findes i backupen
                if selectedGame == nil {
                    var descriptor = FetchDescriptor<Game>(
                        sortBy: [
                            SortDescriptor(\Game.createdAt, order: .reverse)
                        ]
                    )
                    descriptor.fetchLimit = 1

                    selectedGame = try modelContext.fetch(descriptor).first
                }

                selectedRound = nil
                loadLocalBackupInfo()
                isRestoring = false

                resultSheet = .success(
                    title: String(localized: "Backup gendannet"),
                    message: String(localized: "Dine data er blevet gendannet fra den lokale backup.")
                )

            } catch {
                isRestoring = false

                resultSheet = .error(
                    title: String(localized: "Gendannelse mislykkedes"),
                    message: String(localized: "Fejl ved opret lokal backup: \(error.localizedDescription)")
                )
            }
        }
    }
    
    private func exportBackupFile() {
        do {
            let url = try exportJSONBackup(modelContext: modelContext)
            exportItem = ExportItem(url: url)
        } catch {
            resultSheet = .error(
                title: String(localized: "Eksport mislykkedes"),
                message: String(localized: "Fejl eksport: \(error.localizedDescription)")
            )
        }
    }
    
    @MainActor
    private func importBackup(from url: URL, mode: RestoreMode) {
        isRestoring = true

        Task { @MainActor in
            do {
                try importJSONBackup(
                    from: url,
                    modelContext: modelContext,
                    mode: mode
                )

                isRestoring = false
                
                let selectedGameID = selectedGame?.id
                if mode == .replaceAll {
                    selectedGame = nil
                    selectedRound = nil
                }
                // Hent den NYE SwiftData-instans efter importen
                if let selectedGameID {
                    let descriptor = FetchDescriptor<Game>(
                        predicate: #Predicate<Game> { game in
                            game.id == selectedGameID
                        }
                    )

                    selectedGame = try modelContext.fetch(descriptor).first
                }

                switch mode {
                case .replaceAll:
                    resultSheet = .success(
                        title: String(localized: "Import backup"),
                        message: String(localized: "Backupfilen blev importeret og erstattede eksisterende data.")
                    )
                case .mergeMissing:
                    resultSheet = .success(
                        title: String(localized: "Import backup"),
                        message: String(localized: "Backupfilen er blevet flettet med dine eksisterende data.")
                    )
                }

            } catch {
                isRestoring = false
                resultSheet = .error(
                    title: String(localized: "Import mislykkedes"),
                    message: String(localized: "Fejl import: \(error.localizedDescription)")
                )
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        date.formatted(
            date: Date.FormatStyle.DateStyle.abbreviated,
            time: Date.FormatStyle.TimeStyle.shortened
        )
    }
}

#Preview("Backup") {
    @Previewable @State var selectedGame: Game?
    @Previewable @State var selectedRound: Round?

    NavigationStack {
        BackupView(
            selectedGame: $selectedGame,
            selectedRound: $selectedRound
        )
    }
    .modelContainer(PreviewData.container)
}
