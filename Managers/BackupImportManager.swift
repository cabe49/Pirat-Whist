import Foundation

@MainActor
final class BackupImportManager: ObservableObject {
    @Published var incomingURL: URL?
    @Published var pendingBackupInfo: BackupInfo?

    func prepareImport(from sourceURL: URL) throws {
        guard sourceURL.pathExtension.lowercased()
                == BackupConstants.fileExtension.lowercased()
        else {
            throw BackupImportError.invalidFileType
        }

        let didAccess = sourceURL.startAccessingSecurityScopedResource()

        defer {
            if didAccess {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let destinationURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "PendingPiratWhistImport.\(BackupConstants.fileExtension)"
            )

        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }

        if sourceURL.standardizedFileURL != destinationURL.standardizedFileURL {
            try FileManager.default.copyItem(
                at: sourceURL,
                to: destinationURL
            )
        }

        let validation = try loadAndValidateBackup(
            from: destinationURL
        )

        pendingBackupInfo = validation.info
    }

    func removePendingImport(at url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        try? FileManager.default.removeItem(at: url)
    }

    func clearPendingImport() {
        if let url = pendingBackupInfo?.url {
            removePendingImport(at: url)
        }

        pendingBackupInfo = nil
    }
}
