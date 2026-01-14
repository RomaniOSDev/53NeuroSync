//
//  AchievementsViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class AchievementsViewModel: ObservableObject {
    @Published var achievements: [Achievement] = []
    @Published var newlyUnlocked: [Achievement] = []
    @Published var selectedCategory: AchievementCategory? = nil
    
    private let achievementService: AchievementService
    
    enum AchievementCategory: String, CaseIterable {
        case all = "All"
        case unlocked = "Unlocked"
        case locked = "Locked"
    }
    
    init(achievementService: AchievementService) {
        self.achievementService = achievementService
        
        achievementService.$achievements
            .assign(to: &$achievements)
        
        achievementService.$newlyUnlocked
            .assign(to: &$newlyUnlocked)
    }
    
    var filteredAchievements: [Achievement] {
        let filtered: [Achievement]
        
        switch selectedCategory {
        case .unlocked:
            filtered = achievements.filter { $0.isUnlocked }
        case .locked:
            filtered = achievements.filter { !$0.isUnlocked }
        case .all, .none:
            filtered = achievements
        }
        
        return filtered.sorted { first, second in
            if first.isUnlocked != second.isUnlocked {
                return first.isUnlocked && !second.isUnlocked
            }
            return first.progressPercentage > second.progressPercentage
        }
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var totalCount: Int {
        achievements.count
    }
    
    var completionPercentage: Double {
        guard totalCount > 0 else { return 0 }
        return Double(unlockedCount) / Double(totalCount) * 100.0
    }
    
    func clearNewlyUnlocked() {
        achievementService.clearNewlyUnlocked()
    }
}
