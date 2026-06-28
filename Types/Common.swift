import Foundation
import SwiftData

enum AlertType: Identifiable {
    case success(String)
    case error(String)

    var id: String {
        switch self {
        case .success(let message): return "success-\(message)"
        case .error(let message): return "error-\(message)"
        }
    }
}

enum PersistenceController {

    static let storeURL: URL = {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        return appSupport.appendingPathComponent(Bundle.main.infoDictionary?["CFBundleDisplayName"] as! String + ".store")
    }()
    
    static let backupURL: URL = {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
    ).first!
    return documents.appendingPathComponent(Bundle.main.infoDictionary?["CFBundleDisplayName"] as! String)
    }()
    
}


extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
