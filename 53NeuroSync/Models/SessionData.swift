//
//  SessionData.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

struct SessionData: Identifiable, Codable {
    let id: UUID
    let rhythmId: UUID
    let rhythmName: String
    let startTime: Date
    let endTime: Date
    let totalReps: Int
    let syncScore: Double // Percentage of perfect sync
    let phaseTimings: [PhaseTiming] // Actual user phase change timings
    
    init(id: UUID = UUID(), rhythmId: UUID, rhythmName: String, startTime: Date, endTime: Date, totalReps: Int, syncScore: Double, phaseTimings: [PhaseTiming]) {
        self.id = id
        self.rhythmId = rhythmId
        self.rhythmName = rhythmName
        self.startTime = startTime
        self.endTime = endTime
        self.totalReps = totalReps
        self.syncScore = syncScore
        self.phaseTimings = phaseTimings
    }
}

struct PhaseTiming: Codable {
    let phase: RhythmPhase
    let expectedTime: Date
    let actualTime: Date
    let deviation: Double // Deviation in seconds
}
