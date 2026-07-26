import Foundation
import SwiftData

@Model
final class Player {
    @Attribute(.unique) var id: UUID

    var name: String
    var email: String
    var phone: String
    var address: String
    var colorRawValue: Int
    var symbol: String
    var isActive: Bool

    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        email: String = "",
        phone: String = "",
        address: String = "",
        colorRawValue: Int = 0,
        symbol: String = "",
        isActive: Bool = true,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.address = address
        self.colorRawValue = colorRawValue
        self.symbol = symbol
        self.isActive = true
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }
}
extension Player {
    var displayName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var emailAddress: String? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var phoneNumber: String? {
        let trimmed = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var initials: String {
        displayName
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map(String.init)
            .joined()
            .uppercased()
    }
    
    var postalAddress: String? {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

extension Player {
    var playerColor: PlayerColor {
        get {
            PlayerColor(rawValue: colorRawValue) ?? .blue
        }
        set {
            colorRawValue = newValue.rawValue
        }
    }
}

extension Player {
    var playerSymbol: PlayerSymbol {
        get {
            PlayerSymbol(rawValue: symbol) ?? .spade
        }
        set {
            symbol = newValue.rawValue
        }
    }
}

