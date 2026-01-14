//
//  RhythmEngine.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine
import UIKit

enum RhythmEvent {
    case phaseStarted(RhythmPhase, duration: Double)
    case phaseProgress(RhythmPhase, progress: Double, timeLeft: Double)
    case phaseCompleted(RhythmPhase)
    case repCompleted(Int)
    case sessionCompleted
}

class RhythmEngine {
    // MARK: - Published Properties
    @Published var currentPhase: RhythmPhase = .eccentric
    @Published var phaseProgress: Double = 0.0
    @Published var phaseTimeLeft: Double = 0.0
    @Published var currentRep: Int = 1
    
    // MARK: - Private Properties
    private let rhythm: TrainingRhythm
    private let totalReps: Int
    private var displayLink: CADisplayLink?
    private var phaseStartTime: Date?
    private var currentPhaseIndex: Int = 0
    private var isRunning: Bool = false
    
    private let phaseSequence: [RhythmPhase] = [.eccentric, .pauseBottom, .concentric, .pauseTop]
    private var phaseDurations: [Double] {
        [
            rhythm.phases.eccentric,
            rhythm.phases.pauseBottom,
            rhythm.phases.concentric,
            rhythm.phases.pauseTop
        ]
    }
    
    // MARK: - Event Publisher
    private let eventSubject = PassthroughSubject<RhythmEvent, Never>()
    var events: AnyPublisher<RhythmEvent, Never> {
        eventSubject.eraseToAnyPublisher()
    }
    
    // MARK: - Initialization
    init(rhythm: TrainingRhythm, totalReps: Int = 12) {
        self.rhythm = rhythm
        self.totalReps = totalReps
        self.phaseTimeLeft = rhythm.phases.eccentric
    }
    
    deinit {
        stop()
    }
    
    // MARK: - Public Methods
    func start() {
        guard !isRunning else { return }
        isRunning = true
        currentRep = 1
        currentPhaseIndex = 0
        startPhase()
        setupDisplayLink()
    }
    
    func pause() {
        isRunning = false
        displayLink?.invalidate()
        displayLink = nil
    }
    
    func resume() {
        guard !isRunning else { return }
        isRunning = true
        setupDisplayLink()
    }
    
    func stop() {
        isRunning = false
        displayLink?.invalidate()
        displayLink = nil
        currentRep = 1
        currentPhaseIndex = 0
        phaseStartTime = nil
    }
    
    func reset() {
        stop()
        currentPhase = .eccentric
        phaseProgress = 0.0
        phaseTimeLeft = rhythm.phases.eccentric
    }
    
    // MARK: - Private Methods
    private func startPhase() {
        // Skip phases with zero duration
        while currentPhaseIndex < phaseSequence.count {
            let duration = phaseDurations[currentPhaseIndex]
            if duration > 0 {
                let phase = phaseSequence[currentPhaseIndex]
                currentPhase = phase
                phaseTimeLeft = duration
                phaseProgress = 0.0
                phaseStartTime = Date()
                
                // Send phase started event
                eventSubject.send(.phaseStarted(phase, duration: duration))
                
                return
            }
            currentPhaseIndex += 1
        }
        
        // All phases completed, move to next rep
        completeRep()
    }
    
    private func completeRep() {
        currentRep += 1
        eventSubject.send(.repCompleted(currentRep - 1))
        
        if currentRep > totalReps {
            // Session completed
            isRunning = false
            displayLink?.invalidate()
            displayLink = nil
            eventSubject.send(.sessionCompleted)
            return
        }
        
        // Start next rep
        currentPhaseIndex = 0
        startPhase()
    }
    
    private func setupDisplayLink() {
        displayLink?.invalidate()
        displayLink = CADisplayLink(target: self, selector: #selector(updateDisplay))
        displayLink?.preferredFramesPerSecond = 60
        displayLink?.add(to: .main, forMode: .common)
    }
    
    @objc private func updateDisplay() {
        guard isRunning, let phaseStart = phaseStartTime else { return }
        
        let duration = phaseDurations[currentPhaseIndex]
        guard duration > 0 else {
            // Skip zero-duration phases immediately
            currentPhaseIndex += 1
            startPhase()
            return
        }
        
        let elapsed = Date().timeIntervalSince(phaseStart)
        phaseTimeLeft = max(0, duration - elapsed)
        phaseProgress = min(1.0, elapsed / duration)
        
        // Send progress update
        eventSubject.send(.phaseProgress(
            currentPhase,
            progress: phaseProgress,
            timeLeft: phaseTimeLeft
        ))
        
        if phaseTimeLeft <= 0 {
            // Phase completed
            eventSubject.send(.phaseCompleted(currentPhase))
            
            // Move to next phase
            currentPhaseIndex += 1
            if currentPhaseIndex >= phaseSequence.count {
                completeRep()
            } else {
                startPhase()
            }
        }
    }
}
