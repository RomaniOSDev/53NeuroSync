//
//  AchievementsView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct AchievementsView: View {
    @StateObject var viewModel: AchievementsViewModel
    @State private var showUnlockedAlert = false
    
    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header stats
                VStack(spacing: 16) {
                    Text("Achievements")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 24) {
                        StatCard(
                            title: "Unlocked",
                            value: "\(viewModel.unlockedCount)",
                            total: "/\(viewModel.totalCount)",
                            color: Color.nsPulse
                        )
                        
                        StatCard(
                            title: "Progress",
                            value: String(format: "%.0f", viewModel.completionPercentage),
                            total: "%",
                            color: Color.nsNebula
                        )
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 20)
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(AchievementsViewModel.AchievementCategory.allCases, id: \.self) { category in
                            CategoryButton(
                                title: category.rawValue,
                                isSelected: viewModel.selectedCategory == category,
                                action: {
                                    viewModel.selectedCategory = category
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
                .background(Color.nsDeepSpace)
                
                // Achievements list
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(viewModel.filteredAchievements) { achievement in
                            AchievementCard(achievement: achievement)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .navigationTitle("Achievements")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checkNewlyUnlocked()
        }
        .alert("Achievement Unlocked!", isPresented: $showUnlockedAlert) {
            Button("OK") {
                viewModel.clearNewlyUnlocked()
            }
        } message: {
            if let first = viewModel.newlyUnlocked.first {
                Text("\(first.title)\n\(first.description)")
            }
        }
    }
    
    private func checkNewlyUnlocked() {
        if !viewModel.newlyUnlocked.isEmpty {
            showUnlockedAlert = true
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let total: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(color)
                
                Text(total)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}


struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.nsPulse.opacity(0.2) : Color.nsNebula.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(achievement.isUnlocked ? Color.nsPulse : Color.white.opacity(0.4))
            }
            
            // Title
            Text(achievement.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.nsNebula.opacity(0.3))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(achievement.isUnlocked ? Color.nsPulse : Color.white.opacity(0.3))
                        .frame(width: geometry.size.width * achievement.progressPercentage, height: 4)
                }
            }
            .frame(height: 4)
            
            // Progress text
            Text("\(achievement.progress)/\(achievement.requirement)")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
            
            // Unlocked badge
            if achievement.isUnlocked {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 10))
                    Text("Unlocked")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(Color.nsPulse)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.nsPulse.opacity(0.2))
                )
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(achievement.isUnlocked ? Color.nsNebula.opacity(0.5) : Color.nsNebula.opacity(0.2))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(achievement.isUnlocked ? Color.nsPulse.opacity(0.5) : Color.clear, lineWidth: 1)
        )
    }
}

#Preview {
    NavigationView {
        AchievementsView(
            viewModel: AchievementsViewModel(
                achievementService: AchievementService()
            )
        )
    }
}
