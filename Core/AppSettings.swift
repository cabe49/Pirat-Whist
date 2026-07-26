import SwiftUI
import Foundation

@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    static let logoImageName = "Logo"
    static let toolbarLogoHeight: CGFloat = 60

    @AppStorage("showSplash")
    var showSplash = true
    @AppStorage("statisticsTopCount")
    var statisticsTopCount = 3
    @AppStorage("confirmDeletion")
    var confirmDeletion = true
    @AppStorage("appAppearance")
    var appAppearance: AppAppearance = .system

    private var gameStartTimeInterval: Double =
        Calendar.current.date(
            bySettingHour: 19,
            minute: 0,
            second: 0,
            of: Date()
        )?.timeIntervalSince1970
        ?? Date().timeIntervalSince1970

    var gameStartTime: Date {
        get {
            Date(timeIntervalSince1970: gameStartTimeInterval)
        }
        set {
            gameStartTimeInterval = newValue.timeIntervalSince1970
        }
    }
    
    private init() {}
}
