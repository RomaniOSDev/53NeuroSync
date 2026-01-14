//
//  Achievement.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation

enum AchievementType: String, Codable {
    case firstSession = "first_session"
    case sessionsCount = "sessions_count"
    case syncScore = "sync_score"
    case rhythmCategories = "rhythm_categories"
    case customRhythms = "custom_rhythms"
    case perfectSync = "perfect_sync"
    case marathon = "marathon"
}

struct Achievement: Identifiable, Codable, Equatable {
    let id: String
    let type: AchievementType
    let title: String
    let description: String
    let icon: String
    let requirement: Int // Target value to unlock
    var progress: Int = 0 // Current progress
    var isUnlocked: Bool = false
    var unlockedDate: Date?
    
    init(id: String, type: AchievementType, title: String, description: String, icon: String, requirement: Int) {
        self.id = id
        self.type = type
        self.title = title
        self.description = description
        self.icon = icon
        self.requirement = requirement
    }
    
    var progressPercentage: Double {
        guard requirement > 0 else { return 0 }
        return min(1.0, Double(progress) / Double(requirement))
    }
}

struct AchievementProgress: Codable {
    var totalSessions: Int = 0
    var bestSyncScore: Double = 0.0
    var categoriesUsed: Set<String> = []
    var customRhythmsCreated: Int = 0
    var perfectSyncSessions: Int = 0
    var consecutiveDays: Int = 0
    var lastSessionDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case totalSessions, bestSyncScore, categoriesUsed, customRhythmsCreated, perfectSyncSessions, consecutiveDays, lastSessionDate
    }
    
    init() {}
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalSessions = try container.decode(Int.self, forKey: .totalSessions)
        bestSyncScore = try container.decode(Double.self, forKey: .bestSyncScore)
        let categoriesArray = try container.decode([String].self, forKey: .categoriesUsed)
        categoriesUsed = Set(categoriesArray)
        customRhythmsCreated = try container.decode(Int.self, forKey: .customRhythmsCreated)
        perfectSyncSessions = try container.decode(Int.self, forKey: .perfectSyncSessions)
        consecutiveDays = try container.decode(Int.self, forKey: .consecutiveDays)
        lastSessionDate = try container.decodeIfPresent(Date.self, forKey: .lastSessionDate)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(totalSessions, forKey: .totalSessions)
        try container.encode(bestSyncScore, forKey: .bestSyncScore)
        try container.encode(Array(categoriesUsed), forKey: .categoriesUsed)
        try container.encode(customRhythmsCreated, forKey: .customRhythmsCreated)
        try container.encode(perfectSyncSessions, forKey: .perfectSyncSessions)
        try container.encode(consecutiveDays, forKey: .consecutiveDays)
        try container.encodeIfPresent(lastSessionDate, forKey: .lastSessionDate)
    }
}
