import Foundation

struct PiratWhistBackup: Codable {
    let metadata: BackupMetadata
    let data: BackupData
}

struct BackupMetadata: Codable {
    let formatIdentifier: String
    let formatVersion: Int
    let exportedAt: Date
    let appVersion: String
    let appBuild: String
    let deviceName: String?
    let gameCount: Int
    let roundCount: Int
    let playerCount: Int
    let newestGameDate: Date?
    let oldestGameDate: Date?
}

struct BackupData: Codable {
    let players: [PlayerBackup]
    let games: [GameBackup]
    let rounds: [RoundBackup]
}
