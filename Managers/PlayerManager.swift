import Foundation
import SwiftData

enum PlayerManager {
    
    static func activePlayers(from players: [Player]) -> [Player] {
        players
            .filter { $0.isActive }
            .sorted { $0.displayName < $1.displayName }
    }
    
    static func inactivePlayers(from players: [Player]) -> [Player] {
        players
            .filter { !$0.isActive }
            .sorted { $0.displayName < $1.displayName }
    }
    
    static func player(
        named name: String,
        in players: [Player]
    ) -> Player? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return players.first {
            $0.displayName.caseInsensitiveCompare(trimmedName) == .orderedSame
        }
    }
    
    static func emails(
        for playerNames: [String],
        in players: [Player]
    ) -> [String] {
        playerNames.compactMap { name in
            player(named: name, in: players)?.emailAddress
        }
    }
    
    static func phones(
        for playerNames: [String],
        in players: [Player]
    ) -> [String] {
        playerNames.compactMap { name in
            player(named: name, in: players)?.phoneNumber
        }
    }
    
    static func createPlayer(
        name: String,
        email: String = "",
        phone: String = "",
        in context: ModelContext
    ) {
        let player = Player(
            name: name,
            email: email,
            phone: phone
        )
        
        context.insert(player)
    }
    
    static func deactivate(_ player: Player) {
        player.isActive = false
        player.updatedAt = .now
    }
    
    static func reactivate(_ player: Player) {
        player.isActive = true
        player.updatedAt = .now
    }
    
    static func update(
        _ player: Player,
        name: String,
        email: String,
        phone: String
    ) {
        player.name = name
        player.email = email
        player.phone = phone
        player.updatedAt = .now
    }
    
    static func defaultPlayerNames(
        games: [Game],
        players: [Player]
    ) -> [String] {
        
        if let latestGame = games.first {
            return latestGame.playerNames
        }
        
        return activePlayers(from: players)
            .prefix(5)
            .map(\.displayName)
    }
}

