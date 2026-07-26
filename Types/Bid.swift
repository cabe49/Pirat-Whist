import Foundation
import SwiftData

enum Bid: Int, CaseIterable, Identifiable {
    case seven = 1
    case eight
    case nine
    case ten
    case eleven
    case twelve
    case thirteen
    case sol
    case pureSol
    case table
    case superTable

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .seven: String(localized: "7 stik")
        case .eight: String(localized: "8 stik")
        case .nine: String(localized: "9 stik")
        case .ten: String(localized: "10 stik")
        case .eleven: String(localized: "11 stik")
        case .twelve: String(localized: "12 stik")
        case .thirteen: String(localized: "13 stik")
        case .sol: String(localized: "Sol")
        case .pureSol: String(localized: "Ren Sol")
        case .table: String(localized: "Bordlægger")
        case .superTable: String(localized: "Super Bordlægger")
        }
    }

    var requiredTricks: Int? {
        switch self {
        case .seven: 7
        case .eight: 8
        case .nine: 9
        case .ten: 10
        case .eleven: 11
        case .twelve: 12
        case .thirteen: 13
        case .sol, .pureSol, .table, .superTable: nil
        }
    }

    var specialBase: Int? {
        switch self {
        case .sol: 50
        case .pureSol: 100
        case .table: 150
        case .superTable: 200
        case .seven, .eight, .nine, .ten, .eleven, .twelve, .thirteen: nil
        }
    }

    var maximumAllowedTricks: Int? {
        switch self {
        case .sol, .table: 1
        case .pureSol, .superTable: 0
        case .seven, .eight, .nine, .ten, .eleven, .twelve, .thirteen: nil
        }
    }

    var hasPartner: Bool {
        requiredTricks != nil
    }
}

