//
//  GoalMetronomeSessionViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

final class GoalMetronomeSessionViewModel: ObservableObject {
    @Published var currentSet: Int = 1
    @Published var isResting: Bool = false
    @Published var restTimeLeft: Int = 0
    @Published var activeSessionViewModel: ActiveSessionViewModel
    @Published var completedSessions: [SessionData] = []
    @Published var goalCompleted: Bool = false

    private let baseRhythm: TrainingRhythm
    private let config: GoalMetronomeConfig
    private let settingsStore: SettingsStore
    private var restTimer: Timer?
    private let storageKey = "savedSessions"

    init(baseRhythm: TrainingRhythm, config: GoalMetronomeConfig, settingsStore: SettingsStore) {
        self.baseRhythm = baseRhythm
        self.config = config
        self.settingsStore = settingsStore
        self.activeSessionViewModel = ActiveSessionViewModel(
            rhythm: baseRhythm,
            totalReps: config.repsPerSet,
            settingsStore: settingsStore
        )
        updateRhythmForCurrentSet()
    }

    deinit {
        restTimer?.invalidate()
    }

    func handleSetCompletion(_ session: SessionData) {
        completedSessions.append(session)
        persistSession(session)
        if currentSet >= config.sets {
            goalCompleted = true
            return
        }
        startRest()
    }

    func skipRest() {
        restTimer?.invalidate()
        restTimer = nil
        isResting = false
        startNextSet()
    }

    private func startRest() {
        isResting = true
        restTimeLeft = config.restSeconds
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.restTimeLeft -= 1
            if self.restTimeLeft <= 0 {
                timer.invalidate()
                self.isResting = false
                self.startNextSet()
            }
        }
    }

    private func startNextSet() {
        currentSet += 1
        updateRhythmForCurrentSet()
    }

    private func updateRhythmForCurrentSet() {
        let rhythm = adjustedRhythm(forSet: currentSet)
        activeSessionViewModel = ActiveSessionViewModel(
            rhythm: rhythm,
            totalReps: config.repsPerSet,
            settingsStore: settingsStore
        )
    }

    private func adjustedRhythm(forSet set: Int) -> TrainingRhythm {
        let step = max(0, Double(set - 1)) * (config.tempoIncreasePercent / 100)
        let multiplier = max(0.4, 1.0 - step)

        let phases = RhythmPhases(
            eccentric: max(0.3, baseRhythm.phases.eccentric * multiplier),
            pauseBottom: max(0.0, baseRhythm.phases.pauseBottom * multiplier),
            concentric: max(0.3, baseRhythm.phases.concentric * multiplier),
            pauseTop: max(0.0, baseRhythm.phases.pauseTop * multiplier)
        )

        return TrainingRhythm(
            id: baseRhythm.id,
            name: baseRhythm.name,
            category: baseRhythm.category,
            phases: phases,
            lastUsed: baseRhythm.lastUsed,
            useCount: baseRhythm.useCount
        )
    }

    private func persistSession(_ session: SessionData) {
        var stored: [SessionData] = []
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([SessionData].self, from: data) {
            stored = decoded
        }
        stored.append(session)
        if let data = try? JSONEncoder().encode(stored) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
