//
//  GoalMetronomeConfig.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

struct GoalMetronomeConfig: Codable, Equatable {
    var sets: Int
    var repsPerSet: Int
    var restSeconds: Int
    var tempoIncreasePercent: Double

    static var `default`: GoalMetronomeConfig {
        GoalMetronomeConfig(sets: 3, repsPerSet: 12, restSeconds: 60, tempoIncreasePercent: 5)
    }
}
