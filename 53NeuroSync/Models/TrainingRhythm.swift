//
//  TrainingRhythm.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

enum RhythmCategory: String, CaseIterable, Codable {
    case strength = "Strength"
    case yoga = "Yoga"
    case breath = "Breath"
    case cardio = "Cardio"
}

struct TrainingRhythm: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let category: RhythmCategory
    let phases: RhythmPhases
    var lastUsed: Date?
    var useCount: Int
    
    init(id: UUID = UUID(), name: String, category: RhythmCategory, phases: RhythmPhases, lastUsed: Date? = nil, useCount: Int = 0) {
        self.id = id
        self.name = name
        self.category = category
        self.phases = phases
        self.lastUsed = lastUsed
        self.useCount = useCount
    }
}

struct RhythmPhases: Codable, Equatable {
    var eccentric: Double      // Eccentric phase duration in seconds
    var pauseBottom: Double    // Pause at bottom
    var concentric: Double     // Concentric phase duration
    var pauseTop: Double       // Pause at top
    
    var totalDuration: Double {
        eccentric + pauseBottom + concentric + pauseTop
    }
    
    init(eccentric: Double = 2.0, pauseBottom: Double = 0.0, concentric: Double = 1.0, pauseTop: Double = 0.0) {
        self.eccentric = eccentric
        self.pauseBottom = pauseBottom
        self.concentric = concentric
        self.pauseTop = pauseTop
    }
    
    func tempoString() -> String {
        "\(Int(eccentric))-\(Int(pauseBottom))-\(Int(concentric))-\(Int(pauseTop))"
    }
}

enum RhythmPhase: String, Codable {
    case eccentric = "Lower"
    case pauseBottom = "Pause"
    case concentric = "Explode!"
    case pauseTop = "Hold"
}
