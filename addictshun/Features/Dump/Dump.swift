//
//  Dump.swift
//  addictshun
//
//  A thought dump: everything in your head, written as it comes,
//  plus what triggered it. Stored locally as JSON.
//

import SwiftUI
import Observation

enum DumpTrigger: String, Codable, CaseIterable, Identifiable {
    case post, message, song, idle, person, studies, other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .post: "a post"
        case .message: "a message"
        case .song: "a song"
        case .idle: "being idle"
        case .person: "a person"
        case .studies: "study stress"
        case .other: "something else"
        }
    }
}

struct Dump: Codable, Identifiable, Equatable {
    var id = UUID()
    var createdAt = Date()
    var text: String
    var trigger: DumpTrigger?
    /// True when the dump was opened from a shield nudge rather than by hand.
    var cameFromUrge: Bool
}

@Observable
final class DumpStore {
    private(set) var dumps: [Dump] = []
    private let fileURL: URL

    init(fileURL: URL = URL.documentsDirectory.appending(path: "dumps.json")) {
        self.fileURL = fileURL
        load()
    }

    func add(_ dump: Dump) {
        dumps.insert(dump, at: 0)
        save()
    }

    func delete(at offsets: IndexSet) {
        dumps.remove(atOffsets: offsets)
        save()
    }

    /// The trigger tagged most often in the last 7 days, if any.
    var topTriggerThisWeek: DumpTrigger? {
        let weekAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let recent = dumps.filter { $0.createdAt >= weekAgo }.compactMap(\.trigger)
        let counts = Dictionary(grouping: recent, by: { $0 }).mapValues(\.count)
        return counts.max { $0.value < $1.value }?.key
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        do {
            dumps = try JSONDecoder().decode([Dump].self, from: data)
        } catch {
            print("Dump load failed: \(error.localizedDescription)")
        }
    }

    private func save() {
        do {
            try JSONEncoder().encode(dumps).write(to: fileURL, options: .atomic)
        } catch {
            print("Dump save failed: \(error.localizedDescription)")
        }
    }
}
