//
//  BlockModel.swift
//  addictshun
//

import CoreMotion
import FamilyControls
import Foundation
import Observation

@MainActor
@Observable
final class BlockModel {
    private(set) var state: BlockState
    /// Steps since the last pass ended. nil until the first reading, or if steps can't be read.
    private(set) var steps: Int?
    private(set) var problem: String?
    /// Why something couldn't be opened. Separate so the next step reading doesn't clear it.
    private(set) var openProblem: String?

    @ObservationIgnored private let screenTime = ScreenTimeService()
    @ObservationIgnored private var lastShielded: FamilyActivitySelection?
    @ObservationIgnored private let pedometer = CMPedometer()

    init() {
        let saved = AddictionReliefStore.load()
        state = saved ?? BlockState()
        if saved != nil {
            _ = state.settle()
            saveAndApply()
            try? screenTime.scheduleRemovals(state.removals)
        }
    }

    var canStartPass: Bool {
        state.openUntil == nil && (steps ?? 0) >= BlockState.stepsPerPass
    }

    func requestAuthorization() async throws {
        try await screenTime.requestAuthorization()
        // Shields set before access was granted don't stick.
        if !state.blocked.isEmpty { saveAndApply() }
    }

    func refresh() async {
        if state.settle() || state.shielded() != lastShielded { saveAndApply() }
        guard !state.blocked.isEmpty, state.openUntil == nil else { return }

        guard CMPedometer.isStepCountingAvailable() else {
            problem = "This device can't count steps."
            return
        }
        do {
            let countFrom = state.stepsCountFrom
            let count = try await stepCount(from: countFrom)
            // A pass may have started while this was loading. Those steps are spent.
            guard countFrom == state.stepsCountFrom else { return }
            steps = count
            problem = nil
        } catch {
            steps = nil
            problem = CMPedometer.authorizationStatus() == .denied
                ? "Turn on Motion & Fitness for addictshun in Settings so your steps count."
                : "Couldn't read your steps just now."
        }
    }

    func edit(to selection: FamilyActivitySelection) {
        openProblem = nil
        var next = state
        next.edit(to: selection)
        do {
            // Only let something open later if it's set to lock again.
            guard next.removals.isEmpty || AddictionReliefStore.isShared else { throw CocoaError(.featureUnsupported) }
            try screenTime.scheduleRemovals(next.removals)
            state = next
        } catch {
            // Keep the new blocks, skip the unticking.
            state.edit(to: state.wanted.union(selection))
            openProblem = "Couldn't set the timer to lock those again, so they stay blocked. Try again."
            print("Untick schedule failed: \(error.localizedDescription)")
        }
        saveAndApply()
    }

    func keepBlocked(_ id: BlockState.Removal.ID) {
        state.keepBlocked(id)
        saveAndApply()
    }

    func startPass() {
        guard AddictionReliefStore.isShared else {
            openProblem = "This install is missing its app group, so it couldn't lock again after."
            return
        }
        var next = state
        guard next.startPass(steps: steps ?? 0) else { return }
        do {
            // Saved first because ShunMonitor reads it as soon as the schedule starts.
            AddictionReliefStore.save(next)
            // Only open up once something is set to lock it again.
            try screenTime.scheduleRelock()
        } catch {
            AddictionReliefStore.save(state)
            openProblem = "Couldn't set the 5 minute timer, so everything stays blocked. Try again."
            print("Relock schedule failed: \(error.localizedDescription)")
            return
        }
        state = next
        openProblem = nil
        steps = nil
        saveAndApply()
    }

    private func stepCount(from start: Date) async throws -> Int {
        try await withCheckedThrowingContinuation { continuation in
            pedometer.queryPedometerData(from: start, to: .now) { data, error in
                if let data {
                    continuation.resume(returning: data.numberOfSteps.intValue)
                } else {
                    continuation.resume(throwing: error ?? CocoaError(.featureUnsupported))
                }
            }
        }
    }

    private func saveAndApply() {
        AddictionReliefStore.save(state)
        screenTime.applyShield(for: state)
        lastShielded = state.shielded()
    }
}
