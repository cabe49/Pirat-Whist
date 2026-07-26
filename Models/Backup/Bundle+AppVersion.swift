import Foundation

extension Bundle {
    var appVersion: String {
        object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? String(localized: "Ukendt")
    }

    var appBuild: String {
        object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? String(localized: "Ukendt")
    }
}
