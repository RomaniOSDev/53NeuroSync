//
//  AppSettings.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

struct PhaseSignalSettings: Codable, Equatable {
    var sound: Bool
    var haptic: Bool
    var voice: Bool
    var visual: Bool

    static var `default`: PhaseSignalSettings {
        PhaseSignalSettings(sound: true, haptic: true, voice: false, visual: true)
    }
}

struct AppSettings: Codable, Equatable {
    var soundEnabled: Bool
    var hapticEnabled: Bool
    var voiceEnabled: Bool
    var visualEnabled: Bool
    var phaseSettings: [String: PhaseSignalSettings]

    static var `default`: AppSettings {
        var settings = AppSettings(
            soundEnabled: true,
            hapticEnabled: true,
            voiceEnabled: false,
            visualEnabled: true,
            phaseSettings: [:]
        )
        for phase in [RhythmPhase.eccentric, .pauseBottom, .concentric, .pauseTop] {
            settings.phaseSettings[phase.rawValue] = PhaseSignalSettings.default
        }
        return settings
    }

    func settings(for phase: RhythmPhase) -> PhaseSignalSettings {
        phaseSettings[phase.rawValue] ?? PhaseSignalSettings.default
    }
}
