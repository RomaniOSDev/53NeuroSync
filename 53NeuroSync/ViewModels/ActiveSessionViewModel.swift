//
//  ActiveSessionViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class ActiveSessionViewModel: ObservableObject {
    @Published var isActive: Bool = false
    @Published var currentPhase: RhythmPhase = .eccentric
    @Published var phaseTimeLeft: Double = 0.0
    @Published var currentRep: Int = 1
    @Published var totalReps: Int = 12
    @Published var phaseProgress: Double = 0.0
    @Published var sessionCompleted: Bool = false
    @Published var isVisualEnabled: Bool = true
    
    private let rhythm: TrainingRhythm
    private let rhythmEngine: RhythmEngine
    private let settingsStore: SettingsStore
    private let signalManager = SignalManager()
    private var cancellables = Set<AnyCancellable>()
    private var sessionStartTime: Date?
    private var phaseTimings: [PhaseTiming] = []
    private var currentPhaseStartTime: Date?
    
    init(rhythm: TrainingRhythm, totalReps: Int = 12, settingsStore: SettingsStore) {
        self.rhythm = rhythm
        self.totalReps = totalReps
        self.settingsStore = settingsStore
        self.rhythmEngine = RhythmEngine(rhythm: rhythm, totalReps: totalReps)
        
        setupBindings()
    }
    
    private func setupBindings() {
        // Bind RhythmEngine published properties
        rhythmEngine.$currentPhase
            .assign(to: &$currentPhase)
        
        rhythmEngine.$phaseTimeLeft
            .assign(to: &$phaseTimeLeft)
        
        rhythmEngine.$phaseProgress
            .assign(to: &$phaseProgress)
        
        rhythmEngine.$currentRep
            .assign(to: &$currentRep)
        
        // Subscribe to rhythm engine events
        rhythmEngine.events
            .sink { [weak self] event in
                self?.handleRhythmEvent(event)
            }
            .store(in: &cancellables)
    }
    
    private func handleRhythmEvent(_ event: RhythmEvent) {
        switch event {
        case .phaseStarted(let phase, let duration):
            currentPhaseStartTime = Date()
            // Expected time will be used when user manually changes phase
            signalManager.playPhaseCue(phase: phase, settings: settingsStore.settings)
            let phaseSettings = settingsStore.settings.settings(for: phase)
            isVisualEnabled = settingsStore.settings.visualEnabled && phaseSettings.visual
            
        case .phaseProgress(let phase, let progress, let timeLeft):
            // Progress updates are already handled by @Published bindings
            // This event can be used for additional analytics if needed
            break
            
        case .phaseCompleted(let phase):
            // Phase completed, prepare for next
            break
            
        case .repCompleted(let repNumber):
            // Rep completed
            break
            
        case .sessionCompleted:
            sessionCompleted = true
            isActive = false
        }
    }
    
    func startSession() {
        guard !isActive else { return }
        isActive = true
        sessionStartTime = Date()
        sessionCompleted = false
        phaseTimings = []
        currentPhaseStartTime = nil
        
        rhythmEngine.start()
    }
    
    func pauseSession() {
        isActive = false
        rhythmEngine.pause()
    }
    
    func resumeSession() {
        guard !isActive else { return }
        isActive = true
        rhythmEngine.resume()
    }
    
    func stopSession() {
        isActive = false
        rhythmEngine.stop()
        if currentRep > totalReps {
            sessionCompleted = true
        }
    }
    
    func cancelSession() {
        isActive = false
        rhythmEngine.stop()
        // Reset session state without marking as completed
        sessionStartTime = nil
        phaseTimings = []
        currentPhaseStartTime = nil
    }
    
    func userPhaseChange() {
        guard isActive else { return }
        let actualTime = Date()
        
        // Use current phase start time as expected time if available
        let expectedTime = currentPhaseStartTime ?? actualTime
        let deviation = abs(actualTime.timeIntervalSince(expectedTime))
        
        let timing = PhaseTiming(
            phase: currentPhase,
            expectedTime: expectedTime,
            actualTime: actualTime,
            deviation: deviation
        )
        phaseTimings.append(timing)
        
        // Update current phase start time for next phase
        currentPhaseStartTime = actualTime
    }
    
    func calculateSyncScore() -> Double {
        guard !phaseTimings.isEmpty else { return 0.0 }
        let perfectWindow: Double = 0.3 // ±0.3 seconds
        let perfectTimings = phaseTimings.filter { $0.deviation <= perfectWindow }
        return Double(perfectTimings.count) / Double(phaseTimings.count) * 100.0
    }
    
    func getSessionData() -> SessionData? {
        guard let startTime = sessionStartTime else { return nil }
        return SessionData(
            rhythmId: rhythm.id,
            rhythmName: rhythm.name,
            startTime: startTime,
            endTime: Date(),
            totalReps: currentRep - 1,
            syncScore: calculateSyncScore(),
            phaseTimings: phaseTimings
        )
    }
    
    // Expected times are now calculated dynamically based on actual phase start times
    // This provides more accurate sync scoring
}
