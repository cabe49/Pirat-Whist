import Foundation
import SwiftData
import UIKit

enum RestoreMode {
    case replaceAll
    case mergeMissing
}

struct PlayerBackup: Codable {
    let id: UUID
    let name: String
    let email: String
    let phone: String
    let address: String
    let colorRawValue: Int
    let symbol: String
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
}

struct GameBackup: Codable {
    let id: UUID
    let createdAt: Date
    let updatedAt: Date
    let startTime: Date
    let endTime: Date?

    let player1ID: UUID?
    let player2ID: UUID?
    let player3ID: UUID?
    let player4ID: UUID?
    let player5ID: UUID?
    let hostID: UUID?

    let result1: Int
    let result2: Int
    let result3: Int
    let result4: Int
    let result5: Int
}

struct RoundBackup: Codable {
    let id: UUID
    let createdAt: Date
    let updatedAt: Date
    let roundNumber: Int

    let declarer: Int
    let partner: Int
    let bidRawValue: Int
    let declarerAlone: Bool
    let trumpDoubled: Bool
    let flipCount: Int
    let tricks: Int

    let point1: Int
    let point2: Int
    let point3: Int
    let point4: Int
    let point5: Int

    let gameID: UUID?
}

@MainActor
func exportJSONBackup(modelContext: ModelContext) throws -> URL {
    try modelContext.save()   // pænt og sikkert før export
    
    let players = try modelContext.fetch(FetchDescriptor<Player>())
    let games = try modelContext.fetch(FetchDescriptor<Game>())
    let rounds = try modelContext.fetch(FetchDescriptor<Round>())

    let playerBackups = players.map {
        PlayerBackup(
            id: $0.id,
            name: $0.name,
            email: $0.email,
            phone: $0.phone,
            address: $0.address,
            colorRawValue: $0.colorRawValue,
            symbol: $0.symbol,
            isActive: $0.isActive,
            createdAt: $0.createdAt,
            updatedAt: $0.updatedAt
        )
    }

    let gameBackups = games.map {
        GameBackup(
            id: $0.id,
            createdAt: $0.createdAt,
            updatedAt: $0.updatedAt,
            startTime: $0.startTime,
            endTime: $0.endTime,
            player1ID: $0.player1?.id,
            player2ID: $0.player2?.id,
            player3ID: $0.player3?.id,
            player4ID: $0.player4?.id,
            player5ID: $0.player5?.id,
            hostID: $0.host?.id,
            result1: $0.result1,
            result2: $0.result2,
            result3: $0.result3,
            result4: $0.result4,
            result5: $0.result5
        )
    }

    let roundBackups = rounds.map {
        RoundBackup(
            id: $0.id,
            createdAt: $0.createdAt,
            updatedAt: $0.updatedAt,
            roundNumber: $0.roundNumber,
            declarer: $0.declarer,
            partner: $0.partner,
            bidRawValue: $0.bidRawValue,
            declarerAlone: $0.declarerAlone,
            trumpDoubled: $0.trumpDoubled,
            flipCount: $0.flipCount,
            tricks: $0.tricks,
            point1: $0.point1,
            point2: $0.point2,
            point3: $0.point3,
            point4: $0.point4,
            point5: $0.point5,
            gameID: $0.game?.id
        )
    }

    let gameDates = games.map(\.startTime)

    let backup = PiratWhistBackup(
        metadata: BackupMetadata(
            formatIdentifier: BackupConstants.formatIdentifier,
            formatVersion: BackupConstants.currentFormatVersion,
            exportedAt: .now,
            appVersion: Bundle.main.object(
                forInfoDictionaryKey: "CFBundleShortVersionString"
            ) as? String ?? String(localized: "Ukendt"),
            appBuild: Bundle.main.object(
                forInfoDictionaryKey: "CFBundleVersion"
            ) as? String ?? String(localized: "Ukendt"),
            deviceName: UIDevice.current.name,
            gameCount: gameBackups.count,
            roundCount: roundBackups.count,
            playerCount: playerBackups.count,
            newestGameDate: gameDates.max(),
            oldestGameDate: gameDates.min()
        ),
        data: BackupData(
            players: playerBackups,
            games: gameBackups,
            rounds: roundBackups
        )
    )
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    encoder.dateEncodingStrategy = .iso8601

    let data = try encoder.encode(backup)

    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("\(BackupConstants.backupPrefix).\(BackupConstants.fileExtension)")

    try data.write(to: url, options: .atomic)

    return url
}

@MainActor
func importJSONBackup(
    from url: URL,
    modelContext: ModelContext,
    mode: RestoreMode
) throws {
    let validation = try loadAndValidateBackup(from: url)
    let backup = validation.backup

    switch mode {
    case .replaceAll:
        try deleteExistingData(modelContext: modelContext)
        try insertBackup(backup, modelContext: modelContext)

    case .mergeMissing:
        try mergeBackup(backup, modelContext: modelContext)
    }

    try modelContext.save()
}

@MainActor
func insertBackup(
    _ backup: PiratWhistBackup,
    modelContext: ModelContext
) throws {
    var playerMap: [UUID: Player] = [:]
    var gameMap: [UUID: Game] = [:]

    for item in backup.data.players {
        let player = Player(
            id: item.id,
            name: item.name,
            email: item.email,
            phone: item.phone,
            address: item.address,
            colorRawValue: item.colorRawValue,
            symbol: item.symbol,
            createdAt: item.createdAt
        )

        player.isActive = item.isActive
        player.updatedAt = item.updatedAt

        modelContext.insert(player)
        playerMap[item.id] = player
    }

    for item in backup.data.games {
        let game = Game(
            id: item.id,
            createdAt: item.createdAt,
            startTime: item.startTime,
            endTime: item.endTime
        )

        game.updatedAt = item.updatedAt
        game.player1 = item.player1ID.flatMap { playerMap[$0] }
        game.player2 = item.player2ID.flatMap { playerMap[$0] }
        game.player3 = item.player3ID.flatMap { playerMap[$0] }
        game.player4 = item.player4ID.flatMap { playerMap[$0] }
        game.player5 = item.player5ID.flatMap { playerMap[$0] }
        game.host = item.hostID.flatMap { playerMap[$0] }

        game.result1 = item.result1
        game.result2 = item.result2
        game.result3 = item.result3
        game.result4 = item.result4
        game.result5 = item.result5

        modelContext.insert(game)
        gameMap[item.id] = game
    }

    for item in backup.data.rounds {
        guard let gameID = item.gameID,
              let game = gameMap[gameID],
              let bid = Bid(rawValue: item.bidRawValue)
        else { continue }

        let round = Round(
            id: item.id,
            createdAt: item.createdAt,
            roundNumber: item.roundNumber,
            declarer: item.declarer,
            partner: item.partner,
            bid: bid,
            declarerAlone: item.declarerAlone,
            trumpDoubled: item.trumpDoubled,
            flipCount: item.flipCount,
            tricks: item.tricks,
            points: [
                item.point1,
                item.point2,
                item.point3,
                item.point4,
                item.point5
            ],
            game: game
        )

        round.updatedAt = item.updatedAt
        modelContext.insert(round)
    }
}

@MainActor
func mergeBackup(
    _ backup: PiratWhistBackup,
    modelContext: ModelContext
) throws {
    let existingPlayers = try modelContext.fetch(FetchDescriptor<Player>())
    let existingGames = try modelContext.fetch(FetchDescriptor<Game>())
    let existingRounds = try modelContext.fetch(FetchDescriptor<Round>())

    var playerMap = Dictionary(
        uniqueKeysWithValues: existingPlayers.map { ($0.id, $0) }
    )

    var gameMap = Dictionary(
        uniqueKeysWithValues: existingGames.map { ($0.id, $0) }
    )

    let existingRoundIDs = Set(existingRounds.map(\.id))

    for item in backup.data.players where playerMap[item.id] == nil {
        let player = Player(
            id: item.id,
            name: item.name,
            email: item.email,
            phone: item.phone,
            address: item.address,
            colorRawValue: item.colorRawValue,
            symbol: item.symbol,
            createdAt: item.createdAt
        )

        player.isActive = item.isActive
        player.updatedAt = item.updatedAt

        modelContext.insert(player)
        playerMap[item.id] = player
    }

    for item in backup.data.games where gameMap[item.id] == nil {
        let game = Game(
            id: item.id,
            createdAt: item.createdAt,
            startTime: item.startTime,
            endTime: item.endTime
        )

        game.updatedAt = item.updatedAt

        game.player1 = item.player1ID.flatMap { playerMap[$0] }
        game.player2 = item.player2ID.flatMap { playerMap[$0] }
        game.player3 = item.player3ID.flatMap { playerMap[$0] }
        game.player4 = item.player4ID.flatMap { playerMap[$0] }
        game.player5 = item.player5ID.flatMap { playerMap[$0] }
        game.host = item.hostID.flatMap { playerMap[$0] }

        game.result1 = item.result1
        game.result2 = item.result2
        game.result3 = item.result3
        game.result4 = item.result4
        game.result5 = item.result5

        modelContext.insert(game)
        gameMap[item.id] = game
    }

    for item in backup.data.rounds where !existingRoundIDs.contains(item.id) {
        guard let gameID = item.gameID,
              let game = gameMap[gameID],
              let bid = Bid(rawValue: item.bidRawValue)
        else { continue }

        let round = Round(
            id: item.id,
            createdAt: item.createdAt,
            roundNumber: item.roundNumber,
            declarer: item.declarer,
            partner: item.partner,
            bid: bid,
            declarerAlone: item.declarerAlone,
            trumpDoubled: item.trumpDoubled,
            flipCount: item.flipCount,
            tricks: item.tricks,
            points: [
                item.point1,
                item.point2,
                item.point3,
                item.point4,
                item.point5
            ],
            game: game
        )

        round.updatedAt = item.updatedAt
        modelContext.insert(round)
    }
}

@MainActor
func deleteExistingData(modelContext: ModelContext) throws {
    let rounds = try modelContext.fetch(FetchDescriptor<Round>())
    for round in rounds {
        modelContext.delete(round)
    }

    let games = try modelContext.fetch(FetchDescriptor<Game>())
    for game in games {
        modelContext.delete(game)
    }

    let players = try modelContext.fetch(FetchDescriptor<Player>())
    for player in players {
        modelContext.delete(player)
    }

    try modelContext.save()
}

@MainActor
func readBackupInfo(from url: URL) throws -> BackupInfo {
    let data = try Data(contentsOf: url)
    
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    
    let backup = try decoder.decode(PiratWhistBackup.self, from: data)
    
    return BackupInfo(
        url: url,
        formatIdentifier: backup.metadata.formatIdentifier,
        formatVersion: backup.metadata.formatVersion,
        exportedAt: backup.metadata.exportedAt,
        appVersion: backup.metadata.appVersion,
        appBuild: backup.metadata.appBuild,
        deviceName: backup.metadata.deviceName,
        playerCount: backup.metadata.playerCount,
        gameCount: backup.metadata.gameCount,
        roundCount: backup.metadata.roundCount,
        oldestGameDate: backup.metadata.oldestGameDate,
        newestGameDate: backup.metadata.newestGameDate
    )
}

@MainActor
func exportJSONGame(
    _ game: Game,
    modelContext: ModelContext
) throws -> URL {
    try modelContext.save()

    let players = [
        game.player1,
        game.player2,
        game.player3,
        game.player4,
        game.player5,
        game.host
    ]
    .compactMap { $0 }

    let uniquePlayers = Dictionary(
        uniqueKeysWithValues: players.map { ($0.id, $0) }
    )
    .values
    .sorted { $0.createdAt < $1.createdAt }

//    let allRounds = try modelContext.fetch(FetchDescriptor<Round>())
//    let gameRounds = allRounds
//        .filter { $0.game?.id == game.id }
//        .sorted { $0.roundNumber < $1.roundNumber }
    let gameRounds = game.rounds.sorted {
        $0.roundNumber < $1.roundNumber
    }
 
    let playerBackups = uniquePlayers.map {
        PlayerBackup(
            id: $0.id,
            name: $0.name,
            email: $0.email,
            phone: $0.phone,
            address: $0.address,
            colorRawValue: $0.colorRawValue,
            symbol: $0.symbol,
            isActive: $0.isActive,
            createdAt: $0.createdAt,
            updatedAt: $0.updatedAt
        )
    }

    let gameBackups = [
        GameBackup(
            id: game.id,
            createdAt: game.createdAt,
            updatedAt: game.updatedAt,
            startTime: game.startTime,
            endTime: game.endTime,
            player1ID: game.player1?.id,
            player2ID: game.player2?.id,
            player3ID: game.player3?.id,
            player4ID: game.player4?.id,
            player5ID: game.player5?.id,
            hostID: game.host?.id,
            result1: game.result1,
            result2: game.result2,
            result3: game.result3,
            result4: game.result4,
            result5: game.result5
        )
    ]

    let roundBackups = gameRounds.map {
        RoundBackup(
            id: $0.id,
            createdAt: $0.createdAt,
            updatedAt: $0.updatedAt,
            roundNumber: $0.roundNumber,
            declarer: $0.declarer,
            partner: $0.partner,
            bidRawValue: $0.bidRawValue,
            declarerAlone: $0.declarerAlone,
            trumpDoubled: $0.trumpDoubled,
            flipCount: $0.flipCount,
            tricks: $0.tricks,
            point1: $0.point1,
            point2: $0.point2,
            point3: $0.point3,
            point4: $0.point4,
            point5: $0.point5,
            gameID: game.id
        )
    }
    
    let backup = PiratWhistBackup(
        metadata: BackupMetadata(
            formatIdentifier: BackupConstants.formatIdentifier,
            formatVersion: BackupConstants.currentFormatVersion,
            exportedAt: .now,
            appVersion: Bundle.main.object(
                forInfoDictionaryKey: "CFBundleShortVersionString"
            ) as? String ?? "Ukendt",
            appBuild: Bundle.main.object(
                forInfoDictionaryKey: "CFBundleVersion"
            ) as? String ?? "Ukendt",
            deviceName: UIDevice.current.name,
            gameCount: gameBackups.count,
            roundCount: roundBackups.count,
            playerCount: playerBackups.count,
            newestGameDate: game.startTime,
            oldestGameDate: game.startTime
        ),
        data: BackupData(
            players: playerBackups,
            games: gameBackups,
            rounds: roundBackups
        )
    )

    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    encoder.dateEncodingStrategy = .iso8601

    let data = try encoder.encode(backup)

    let dateText = game.startTime.formatted(
        .dateTime
            .year()
            .month(.twoDigits)
            .day(.twoDigits)
    )

    let safeDateText = dateText
        .replacingOccurrences(of: "/", with: "-")
        .replacingOccurrences(of: ".", with: "-")
        .replacingOccurrences(of: " ", with: "-")

    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent(
            "PiratWhist-Spilaften-\(safeDateText).\(BackupConstants.fileExtension)"
        )

    try data.write(to: url, options: .atomic)

    return url
}

func validateBackup(_ backup: PiratWhistBackup) throws {
    guard backup.metadata.formatVersion == 1 else {
        throw BackupValidationError.unsupportedVersion(backup.metadata.formatVersion)
    }

    guard !backup.data.players.isEmpty || !backup.data.games.isEmpty || !backup.data.rounds.isEmpty else {
        throw BackupValidationError.emptyBackup
    }

    let playerIDs = backup.data.players.map(\.id)
    let gameIDs = backup.data.games.map(\.id)
    let roundIDs = backup.data.rounds.map(\.id)

    guard Set(playerIDs).count == playerIDs.count else {
        throw BackupValidationError.duplicatePlayerIDs
    }

    guard Set(gameIDs).count == gameIDs.count else {
        throw BackupValidationError.duplicateGameIDs
    }

    guard Set(roundIDs).count == roundIDs.count else {
        throw BackupValidationError.duplicateRoundIDs
    }

    let gameIDSet = Set(gameIDs)

    for round in backup.data.rounds {
        guard let gameID = round.gameID,
              gameIDSet.contains(gameID) else {
            throw BackupValidationError.missingGameForRound(
                roundNumber: round.roundNumber
            )
        }

        guard Bid(rawValue: round.bidRawValue) != nil else {
            throw BackupValidationError.invalidBid(
                roundNumber: round.roundNumber,
                bidRawValue: round.bidRawValue
            )
        }

        let playerNumbers = [
            round.declarer,
            round.partner
        ]

        for number in playerNumbers {
            guard (0...5).contains(number) else {
                throw BackupValidationError.invalidPlayerNumber(number)
            }
        }
    }
}

func loadAndValidateBackup(from url: URL) throws -> BackupValidationResult {
    let data = try Data(contentsOf: url)

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601

    let backup = try decoder.decode(PiratWhistBackup.self, from: data)

    try validateBackup(backup)

    let info = BackupInfo(
        url: url,
        formatIdentifier: backup.metadata.formatIdentifier,
        formatVersion: backup.metadata.formatVersion,
        exportedAt: backup.metadata.exportedAt,
        appVersion: backup.metadata.appVersion,
        appBuild: backup.metadata.appBuild,
        deviceName: backup.metadata.deviceName,
        playerCount: backup.metadata.playerCount,
        gameCount: backup.metadata.gameCount,
        roundCount: backup.metadata.roundCount,
        oldestGameDate: backup.metadata.oldestGameDate,
        newestGameDate: backup.metadata.newestGameDate
    )
    
    return BackupValidationResult(
        backup: backup,
        info: info
    )
}


enum BackupValidationError: LocalizedError {
    case unsupportedVersion(Int)
    case emptyBackup
    case duplicatePlayerIDs
    case duplicateGameIDs
    case duplicateRoundIDs
    case missingGameForRound(roundNumber: Int)
    case invalidBid(roundNumber: Int, bidRawValue: Int)
    case invalidPlayerNumber(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion(let version):
            return String(localized: "Backup-version \(version) understøttes ikke.")

        case .emptyBackup:
            return String(localized: "Backup-filen indeholder ingen data.")

        case .duplicatePlayerIDs:
            return String(localized: "Backup-filen indeholder dubletter blandt spillere.")

        case .duplicateGameIDs:
            return String(localized: "Backup-filen indeholder dubletter blandt spil.")

        case .duplicateRoundIDs:
            return String(localized: "Backup-filen indeholder dubletter blandt runder.")

        case .missingGameForRound(let roundNumber):
            return String(localized: "Runde \(roundNumber) henviser til et spil, der ikke findes i backup-filen.")

        case .invalidBid(let roundNumber, let bidRawValue):
            return String(localized: "Runde \(roundNumber) har en ugyldig melding: \(bidRawValue).")

        case .invalidPlayerNumber(let number):
            return String(localized: "Backup-filen indeholder et ugyldigt spillernummer: \(number).")
        }
    }
}


