import Foundation
import UniformTypeIdentifiers

enum BackupConstants {

    static let formatIdentifier = "dk.piratwhist.backup"
    static let currentFormatVersion = 1
    static let fileExtension = "piratwhist"
    static let mimeType = "application/vnd.piratwhist.backup+json"
    static let utType = UTType.piratWhistBackup
    static let backupPrefix = "PiratWhistBackup"
}
