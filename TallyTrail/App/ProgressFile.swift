import Foundation
import TallyTrailCore

/// Reads and writes the player's progress as one JSON file on the device.
struct ProgressFile {
    private let url: URL

    init() {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        url = folder.appendingPathComponent("progress.json")
    }

    /// An unreadable or missing file gives a fresh start rather than a crash.
    func load() -> PlayerProgress {
        guard let data = try? Data(contentsOf: url),
              let progress = try? JSONDecoder().decode(PlayerProgress.self, from: data) else {
            return PlayerProgress()
        }
        return progress
    }

    func save(_ progress: PlayerProgress) {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        try? data.write(to: url, options: .atomic)
    }

    func delete() {
        try? FileManager.default.removeItem(at: url)
    }
}
