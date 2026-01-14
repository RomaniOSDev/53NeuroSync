//
//  RhythmBuilderViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class RhythmBuilderViewModel: ObservableObject {
    @Published var eccentric: Double = 2.0
    @Published var pauseBottom: Double = 0.0
    @Published var concentric: Double = 1.0
    @Published var pauseTop: Double = 0.0
    @Published var rhythmName: String = ""
    @Published var selectedCategory: RhythmCategory = .strength
    @Published var previewPhase: RhythmPhase = .eccentric
    @Published var previewProgress: Double = 0.0
    
    private var previewTimer: Timer?
    
    var phases: RhythmPhases {
        RhythmPhases(
            eccentric: eccentric,
            pauseBottom: pauseBottom,
            concentric: concentric,
            pauseTop: pauseTop
        )
    }
    
    init() {
        startPreview()
    }
    
    deinit {
        stopPreview()
    }
    
    func startPreview() {
        stopPreview()
        let totalDuration = phases.totalDuration
        guard totalDuration > 0 else { return }
        
        var elapsed: Double = 0
        previewTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            elapsed += 0.05
            
            if elapsed >= totalDuration {
                elapsed = 0
            }
            
            let progress = elapsed / totalDuration
            
            // Determine current phase
            var phaseElapsed = elapsed
            if phaseElapsed < self.eccentric {
                self.previewPhase = .eccentric
                self.previewProgress = phaseElapsed / max(self.eccentric, 0.1)
            } else if phaseElapsed < self.eccentric + self.pauseBottom {
                self.previewPhase = .pauseBottom
                self.previewProgress = self.pauseBottom > 0 ? (phaseElapsed - self.eccentric) / max(self.pauseBottom, 0.1) : 0
            } else if phaseElapsed < self.eccentric + self.pauseBottom + self.concentric {
                self.previewPhase = .concentric
                self.previewProgress = (phaseElapsed - self.eccentric - self.pauseBottom) / max(self.concentric, 0.1)
            } else {
                self.previewPhase = .pauseTop
                self.previewProgress = self.pauseTop > 0 ? (phaseElapsed - self.eccentric - self.pauseBottom - self.concentric) / max(self.pauseTop, 0.1) : 0
            }
        }
    }
    
    private func stopPreview() {
        previewTimer?.invalidate()
        previewTimer = nil
    }
    
    func saveRhythm() -> TrainingRhythm {
        let name = rhythmName.isEmpty ? "Custom \(selectedCategory.rawValue)" : rhythmName
        return TrainingRhythm(
            name: name,
            category: selectedCategory,
            phases: phases
        )
    }
}
