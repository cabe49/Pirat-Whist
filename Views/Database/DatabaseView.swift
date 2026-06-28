import SwiftUI
import SwiftData

struct DatabaseView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentError: Error?
    @State private var showSuccess = false
    @State private var alertType: AlertType?
    
    private var alertTitle: String {
        switch alertType {
        case .success:
            return "Succes"
        case .error:
            return "Fejl"
        case nil:
            return ""
        }
    }
    
    private var alertMessage: String {
        switch alertType {
        case .success(let message):
            return message
        case .error(let message):
            return message
        case nil:
            return ""
        }
    }
    
    private func databaseBackup() {
        let backupManager = SwiftDataBackupManager(
            storeURL: PersistenceController.storeURL)
        do {
            try backupManager.createBackup()
            alertType = .success("Backup blev oprettet i:\n\(PersistenceController.backupURL)")

        } catch {
                alertType = .error(error.localizedDescription + "\n\n\(PersistenceController.backupURL)")
            }
    }
    
    private func databaseRestore() {
        let backupManager = SwiftDataBackupManager(
            storeURL: PersistenceController.storeURL
        )
        do {
            try backupManager.restore(from: PersistenceController.backupURL)
            alertType = .success("Backup blev oprettet i:\n\(PersistenceController.backupURL)")
            // recreate container afterwards
            _ = try ModelContainer(
                for: Game.self, Round.self, Player.self,
                configurations: ModelConfiguration(url: PersistenceController.storeURL)
            )
        } catch {
            alertType = .error(error.localizedDescription)

        }
    }

    let appSupport = FileManager.default.urls(
        for: .applicationSupportDirectory,
        in: .userDomainMask
    ).first!
    
    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Button("Backup", action: databaseBackup)
                        .padding()
                        .background(Color(red: 0, green: 0.5, blue: 0.0))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    
                    Spacer()
                    
                    Button("Restore", action: databaseRestore)
                        .padding()
                        .background(Color(red: 0.5, green: 0.0, blue: 0.0))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }
            .navigationTitle("Database")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarIconButton(
                        systemImage: "xmark",
                        accessibilityLabel: "Luk"
                    ) {
                        dismiss()
                    }
                }
                }
            .alert(
                alertTitle,
                isPresented: Binding(
                    get: { alertType != nil },
                    set: { if !$0 { alertType = nil } }
                )
            ) {
                Button("OK") {
                    alertType = nil
                }
            } message: {
                Text(alertMessage)
            }        }
    }
}

