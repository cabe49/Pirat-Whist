//
//  SwiftDataBackupManager.swift
//  PiratWhist
//
//  Created by Carsten Bech on 21/06/2026.
//


import Foundation

final class SwiftDataBackupManager {
    let storeURL: URL
    init(storeURL: URL) {
        self.storeURL = storeURL
    }

 func createBackup() throws {
        let backupFolder = try backupDirectory()
        let backupURL = backupFolder.appendingPathComponent(Bundle.main.infoDictionary?["CFBundleDisplayName"] as! String)
        try copyStoreFiles(
            from: storeURL,
            toDirectory: backupURL
        )
        //return backupURL
    }

    func restore(from backupURL: URL) throws {
//        let fileManager = FileManager.default
        try removeStoreFiles(at: storeURL)
        try restoreStoreFiles(
            fromDirectory: backupURL,
            to: storeURL
        )
    }

    private func backupDirectory() throws -> URL {
        let fileManager = FileManager.default
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first!
        let backupDir = documents.appendingPathComponent("DatabaseBackup")
        var isDir : ObjCBool = false
        if FileManager.default.fileExists(atPath: backupDir.path(), isDirectory: &isDir) {
            if !isDir.boolValue {
                try fileManager.createDirectory(
                    at: backupDir,
                    withIntermediateDirectories: true
             )
            }
        }
        try FileManager.default.createDirectory(
            at: backupDir,
            withIntermediateDirectories: true
        )
        return backupDir
    }

    private func copyStoreFiles(
        from storeURL: URL,
        toDirectory backupDirectory: URL
    ) throws {
        let fileManager = FileManager.default
        let files = [
            storeURL,
            storeURL.appendingPathExtension("-wal"),
            storeURL.appendingPathExtension("-shm")
        ]
        for file in files {
            if fileManager.fileExists(atPath: file.path) {
                let destination =
                    backupDirectory.appendingPathComponent(file.lastPathComponent)
                try fileManager.copyItem(
                    at: file,
                    to: destination
                )
            }
        }
    }

    private func restoreStoreFiles(
        fromDirectory backupDirectory: URL,
        to storeURL: URL
    ) throws {
        let fileManager = FileManager.default
        let sqliteFile =
            backupDirectory.appendingPathComponent(storeURL.lastPathComponent)
        let walFile =
            backupDirectory.appendingPathComponent(
                storeURL.lastPathComponent + "-wal"
            )
        let shmFile =
            backupDirectory.appendingPathComponent(
                storeURL.lastPathComponent + "-shm"
            )
        if fileManager.fileExists(atPath: sqliteFile.path) {
            try fileManager.copyItem(at: sqliteFile, to: storeURL)
        }
        if fileManager.fileExists(atPath: walFile.path) {
            try fileManager.copyItem(
                at: walFile,
                to: URL(fileURLWithPath: storeURL.path + "-wal")
            )
        }
        if fileManager.fileExists(atPath: shmFile.path) {
            try fileManager.copyItem(
                at: shmFile,
                to: URL(fileURLWithPath: storeURL.path + "-shm")
            )
        }
    }

    private func removeStoreFiles(at storeURL: URL) throws {
        let fileManager = FileManager.default
        let files = [
            storeURL,
            URL(fileURLWithPath: storeURL.path + "-wal"),
            URL(fileURLWithPath: storeURL.path + "-shm")
        ]
        for file in files {
            if fileManager.fileExists(atPath: file.path) {
                try fileManager.removeItem(at: file)
            }
        }
    }
}
