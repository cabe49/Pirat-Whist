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
        address: String = "",
        in context: ModelContext
    ) {
        let player = Player(
            name: name,
            email: email,
            phone: phone,
            address: address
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
        phone: String,
        address: String
    ) {
        player.name = name
        player.email = email
        player.phone = phone
        player.address = address
        player.updatedAt = .now
    }
    
    static func defaultPlayerNames(
        games: [Game],
        players: [Player]
    ) -> [String] {
        
        // Har vi tidligere spil?
        if let latestGame = games.first {
            return latestGame.playerNames
        }
        
        // Ellers de første aktive spillere
        return activePlayers(from: players)
            .prefix(5)
            .map(\.displayName)
    }
    
    static func defaultPlayers(
        games: [Game],
        players: [Player]
    ) -> [Player] {
        if let latestGame = games.sorted(by: { $0.startTime > $1.startTime }).first {
            let latestPlayers = latestGame.players.compactMap { $0 }
            if latestPlayers.count == 5 {
                return latestPlayers
            }
        }

        return players
            .filter(\.isActive)
            .sorted {
                $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending
            }
            .prefix(5)
            .map { $0 }
    }
}

