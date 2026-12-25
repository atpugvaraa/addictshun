//
//  BlockState.swift
//  addictshun
//
//  The rules for getting past a block:
//  - 1,000 steps earn one 5 minute pass. Passes don't stack, and only steps
//    taken after the last pass ended count towards the next one.
//  - Adding a block is instant. Unticking one opens it an hour later, for 5 minutes,
//    then it's blocked again.
//

import Foundation
import FamilyControls

struct BlockState: Codable {
    static let stepsPerPass = 1_000
    static let passLength: TimeInterval = 5 * 60
    static let removalDelay: TimeInterval = 60 * 60

    struct Removal: Codable, Identifiable {
        var id = UUID()
        var selection: FamilyActivitySelection
        var readyAt: Date
        var endsAt: Date { readyAt + BlockState.passLength }

        func isOpen(at now: Date = .now) -> Bool { now >= readyAt && now < endsAt }
    }

    private(set) var blocked: FamilyActivitySelection
    private(set) var removals: [Removal] = []
    private(set) var stepsCountFrom: Date
    private(set) var openUntil: Date?

    init(blocked: FamilyActivitySelection = .init(), now: Date = .now) {
        self.blocked = blocked
        stepsCountFrom = Calendar.current.startOfDay(for: now)
    }

    /// What should be shielded right now.
    func shielded(at now: Date = .now) -> FamilyActivitySelection {
        if let end = openUntil, now < end { return .init() }
        return removals.filter { $0.isOpen(at: now) }.reduce(blocked) { $0.subtracting($1.selection) }
    }

    /// What the picker shows: everything blocked, minus what's waiting to open or open now.
    var wanted: FamilyActivitySelection {
        removals.reduce(blocked) { $0.subtracting($1.selection) }
    }

    mutating func edit(to new: FamilyActivitySelection, now: Date = .now) {
        blocked = blocked.union(new)

        // Ticking something again cancels its removal. The rest keep their original time.
        removals = removals.compactMap { removal in
            var removal = removal
            removal.selection = removal.selection.subtracting(new)
            return removal.selection.isEmpty ? nil : removal
        }

        let unticked = wanted.subtracting(new)
        if !unticked.isEmpty {
            removals.append(Removal(selection: unticked, readyAt: now + Self.removalDelay))
        }
    }

    mutating func keepBlocked(_ id: Removal.ID) {
        removals.removeAll { $0.id == id }
    }

    /// Returns false, changing nothing, if there aren't enough steps or a pass is already running.
    mutating func startPass(steps: Int, now: Date = .now) -> Bool {
        guard openUntil == nil, steps >= Self.stepsPerPass else { return false }
        let end = now + Self.passLength
        openUntil = end
        stepsCountFrom = end
        return true
    }

    /// Clears a finished pass and any unticked blocks whose 5 minutes are over. Returns true if anything changed.
    mutating func settle(now: Date = .now) -> Bool {
        var changed = false
        if let end = openUntil, now >= end {
            openUntil = nil
            changed = true
        }
        if removals.contains(where: { now >= $0.endsAt }) {
            removals.removeAll { now >= $0.endsAt }
            changed = true
        }
        return changed
    }
}

extension FamilyActivitySelection {
    var count: Int { applicationTokens.count + categoryTokens.count + webDomainTokens.count }
    var isEmpty: Bool { count == 0 }

    func union(_ other: Self) -> Self {
        var result = self
        result.applicationTokens.formUnion(other.applicationTokens)
        result.categoryTokens.formUnion(other.categoryTokens)
        result.webDomainTokens.formUnion(other.webDomainTokens)
        return result
    }

    func subtracting(_ other: Self) -> Self {
        var result = self
        result.applicationTokens.subtract(other.applicationTokens)
        result.categoryTokens.subtract(other.categoryTokens)
        result.webDomainTokens.subtract(other.webDomainTokens)
        return result
    }
}
