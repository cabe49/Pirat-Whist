import SwiftData
import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: Self { self }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

@main
struct PiratWhistApp: App {
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var backupImportManager = BackupImportManager()
    @State private var showSplash = true
    @AppStorage("appAppearance")
    private var appAppearance: AppAppearance = .system
    
    var body: some Scene {
        WindowGroup {
            AppCoordinatorView(coordinator: coordinator)
                .environmentObject(backupImportManager)
            .preferredColorScheme(appAppearance.colorScheme)
        }
        .modelContainer(for: [
            Game.self,
            Round.self,
            Player.self
        ])
    }
}

#Preview {
    AppCoordinatorView(coordinator: AppCoordinator())
        .environmentObject(BackupImportManager())
        .modelContainer(for: [
            Game.self,
            Round.self,
            Player.self
        ], inMemory: true)
}

