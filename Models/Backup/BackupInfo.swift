import Foundation

import Foundation

struct BackupInfo: Identifiable {
    var id: URL { url }

    let url: URL

    let formatIdentifier: String
    let formatVersion: Int

    let exportedAt: Date

    let appVersion: String
    let appBuild: String

    let deviceName: String?

    let playerCount: Int
    let gameCount: Int
    let roundCount: Int

    let oldestGameDate: Date?
    let newestGameDate: Date?
}

struct BackupValidationResult {
    let backup: PiratWhistBackup
    let info: BackupInfo
}
