import SwiftUI

class AppCoordinator: ObservableObject {
    @Published var currentView: AppView = .splash
    
    enum AppView {
        case splash
        case main
    }
    
    func switchToMain() {
        withAnimation {
            currentView = .main
        }
    }
    
}

struct AppCoordinatorView: View {
    @ObservedObject var coordinator: AppCoordinator
    @EnvironmentObject private var backupImportManager: BackupImportManager
    @AppStorage("appAppearance")
    private var appAppearance: AppAppearance = .system
    
    var body: some View {
        Group {
            if AppSettings.shared.showSplash {
                switch coordinator.currentView {
                case .splash:
                    SplashLogoView(coordinator: coordinator)

                case .main:
                    ContentView()
                }
            } else {
                ContentView()
            }
        }
        .onOpenURL { url in
            guard url.pathExtension.lowercased() ==
                    BackupConstants.fileExtension else {
                return
            }
            backupImportManager.incomingURL = url
        }
    }
}
