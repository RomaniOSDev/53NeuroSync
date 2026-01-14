//
//  SignalManager.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import AVFoundation
import AudioToolbox
import UIKit

final class SignalManager {
    private let speechSynthesizer = AVSpeechSynthesizer()

    func playPhaseCue(phase: RhythmPhase, settings: AppSettings) {
        let phaseSettings = settings.settings(for: phase)

        if settings.soundEnabled && phaseSettings.sound {
            AudioServicesPlaySystemSound(1104)
        }

        if settings.hapticEnabled && phaseSettings.haptic {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }

        if settings.voiceEnabled && phaseSettings.voice {
            speak(phase: phase)
        }
    }

    private func speak(phase: RhythmPhase) {
        let text = phase.rawValue
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        speechSynthesizer.speak(utterance)
    }
}
