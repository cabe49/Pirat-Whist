import Foundation

enum BackupImportError: LocalizedError {
    case invalidFormat
    case unsupportedVersion(Int)
    case invalidFileType

    var errorDescription: String? {
        switch self {
        case .invalidFormat:
            return String(localized: "Filen har ikke et gyldig PiratWhist-backup format.")
        case .unsupportedVersion(let version):
            return String(localized: "Backupformat version \(version) understøttes ikke.")
        case .invalidFileType:
            return String(localized: "Filen er ikke en gyldig PiratWhist-backup.")

        }
    }
}
