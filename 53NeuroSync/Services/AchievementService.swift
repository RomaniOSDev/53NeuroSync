//
//  AchievementService.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class AchievementService: ObservableObject {
    @Published var achievements: [Achievement] = []
    @Published var newlyUnlocked: [Achievement] = []
    @Published var progress: AchievementProgress = AchievementProgress()
    private let progressKey = "neurosync_achievement_progress"
    private let achievementsKey = "neurosync_achievements"
    
    init() {
        loadProgress()
        initializeAchievements()
        loadAchievements()
        updateAllAchievements()
    }
    
    // MARK: - Public Methods
    
    func recordSession(_ session: SessionData) {
        progress.totalSessions += 1
        progress.bestSyncScore = max(progress.bestSyncScore, session.syncScore)
        
        if session.syncScore >= 100.0 {
            progress.perfectSyncSessions += 1
        }
        
        // Update consecutive days
        updateConsecutiveDays(session.startTime)
        
        saveProgress()
        updateAllAchievements()
    }
    
    func recordCategoryUsed(_ category: RhythmCategory) {
        progress.categoriesUsed.insert(category.rawValue)
        saveProgress()
        updateAllAchievements()
    }
    
    func recordCustomRhythmCreated() {
        progress.customRhythmsCreated += 1
        saveProgress()
        updateAllAchievements()
    }
    
    // MARK: - Private Methods
    
    private func initializeAchievements() {
        achievements = [
            // First session
            Achievement(
                id: "first_session",
                type: .firstSession,
                title: "First Steps",
                description: "Complete your first training session",
                icon: "figure.walk",
                requirement: 1
            ),
            
            // Session count achievements
            Achievement(
                id: "sessions_10",
                type: .sessionsCount,
                title: "Getting Started",
                description: "Complete 10 training sessions",
                icon: "figure.walk.circle.fill",
                requirement: 10
            ),
            Achievement(
                id: "sessions_50",
                type: .sessionsCount,
                title: "Dedicated",
                description: "Complete 50 training sessions",
                icon: "figure.strengthtraining.traditional",
                requirement: 50
            ),
            Achievement(
                id: "sessions_100",
                type: .sessionsCount,
                title: "Centurion",
                description: "Complete 100 training sessions",
                icon: "crown.fill",
                requirement: 100
            ),
            
            // Sync score achievements
            Achievement(
                id: "sync_80",
                type: .syncScore,
                title: "In Sync",
                description: "Achieve 80% sync score",
                icon: "waveform.path",
                requirement: 80
            ),
            Achievement(
                id: "sync_95",
                type: .syncScore,
                title: "Perfect Timing",
                description: "Achieve 95% sync score",
                icon: "checkmark.circle.fill",
                requirement: 95
            ),
            Achievement(
                id: "sync_100",
                type: .perfectSync,
                title: "Flawless",
                description: "Achieve 100% sync score",
                icon: "star.fill",
                requirement: 100
            ),
            
            // Category achievements
            Achievement(
                id: "all_categories",
                type: .rhythmCategories,
                title: "Versatile",
                description: "Use all rhythm categories",
                icon: "square.grid.2x2.fill",
                requirement: 4
            ),
            
            // Custom rhythms
            Achievement(
                id: "custom_5",
                type: .customRhythms,
                title: "Creator",
                description: "Create 5 custom rhythms",
                icon: "pencil.and.outline",
                requirement: 5
            ),
            Achievement(
                id: "custom_10",
                type: .customRhythms,
                title: "Master Builder",
                description: "Create 10 custom rhythms",
                icon: "hammer.fill",
                requirement: 10
            ),
            
            // Perfect sync sessions
            Achievement(
                id: "perfect_5",
                type: .perfectSync,
                title: "Consistent",
                description: "Achieve perfect sync 5 times",
                icon: "checkmark.seal.fill",
                requirement: 5
            ),
            
            // Marathon (consecutive days)
            Achievement(
                id: "streak_7",
                type: .marathon,
                title: "Week Warrior",
                description: "Train for 7 consecutive days",
                icon: "flame.fill",
                requirement: 7
            ),
            Achievement(
                id: "streak_30",
                type: .marathon,
                title: "Monthly Master",
                description: "Train for 30 consecutive days",
                icon: "calendar.badge.clock",
                requirement: 30
            )
        ]
    }
    
    private func updateAllAchievements() {
        var newlyUnlockedThisUpdate: [Achievement] = []
        
        for index in achievements.indices {
            let oldUnlocked = achievements[index].isUnlocked
            achievements[index].progress = getProgress(for: achievements[index])
            achievements[index].isUnlocked = achievements[index].progress >= achievements[index].requirement
            
            if achievements[index].isUnlocked && !oldUnlocked {
                achievements[index].unlockedDate = Date()
                newlyUnlockedThisUpdate.append(achievements[index])
            }
        }
        
        if !newlyUnlockedThisUpdate.isEmpty {
            newlyUnlocked = newlyUnlockedThisUpdate
            saveAchievements()
        }
    }
    
    private func getProgress(for achievement: Achievement) -> Int {
        switch achievement.type {
        case .firstSession:
            return progress.totalSessions >= 1 ? 1 : 0
        case .sessionsCount:
            return progress.totalSessions
        case .syncScore:
            return Int(progress.bestSyncScore)
        case .rhythmCategories:
            return progress.categoriesUsed.count
        case .customRhythms:
            return progress.customRhythmsCreated
        case .perfectSync:
            if achievement.id == "sync_100" {
                return progress.bestSyncScore >= 100 ? 100 : Int(progress.bestSyncScore)
            } else {
                return progress.perfectSyncSessions
            }
        case .marathon:
            return progress.consecutiveDays
        }
    }
    
    private func updateConsecutiveDays(_ sessionDate: Date) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let sessionDay = calendar.startOfDay(for: sessionDate)
        
        if let lastDate = progress.lastSessionDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDiff = calendar.dateComponents([.day], from: lastDay, to: sessionDay).day ?? 0
            
            if daysDiff == 1 {
                // Consecutive day
                progress.consecutiveDays += 1
            } else if daysDiff == 0 {
                // Same day, keep streak
            } else {
                // Streak broken
                progress.consecutiveDays = 1
            }
        } else {
            // First session
            progress.consecutiveDays = 1
        }
        
        progress.lastSessionDate = sessionDate
    }
    
    private func saveProgress() {
        if let data = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(data, forKey: progressKey)
        }
    }
    
    private func loadProgress() {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(AchievementProgress.self, from: data) {
            progress = decoded
        }
    }
    
    private func saveAchievements() {
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: achievementsKey)
        }
    }
    
    private func loadAchievements() {
        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            // Merge with initialized achievements to preserve structure
            for (index, loaded) in decoded.enumerated() {
                if index < achievements.count && achievements[index].id == loaded.id {
                    achievements[index].isUnlocked = loaded.isUnlocked
                    achievements[index].unlockedDate = loaded.unlockedDate
                }
            }
        }
    }
    
    func clearNewlyUnlocked() {
        newlyUnlocked = []
    }
}
