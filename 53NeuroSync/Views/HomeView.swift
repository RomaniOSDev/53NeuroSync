//
//  HomeView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI
import Combine

struct HomeView: View {
    @ObservedObject var libraryViewModel: RhythmLibraryViewModel
    @ObservedObject var achievementService: AchievementService
    @Binding var selectedRhythm: TrainingRhythm?
    @Binding var showingBuilder: Bool
    @Binding var showingGoalMetronome: Bool
    @Binding var showingStats: Bool
    @Binding var showingAchievements: Bool
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header with greeting
                HeaderSection()
                
                // Quick actions
                QuickActionsSection(
                    achievementService: achievementService,
                    showingBuilder: $showingBuilder,
                    showingGoalMetronome: $showingGoalMetronome,
                    showingStats: $showingStats,
                    showingAchievements: $showingAchievements
                )
                
                // Stats cards
                StatsSection(achievementService: achievementService)
                
                // Recent rhythms
                if !libraryViewModel.recentRhythms.isEmpty {
                    RecentRhythmsSection(
                        rhythms: libraryViewModel.recentRhythms,
                        selectedRhythm: $selectedRhythm,
                        libraryViewModel: libraryViewModel
                    )
                }
                
                // All rhythms section
                AllRhythmsSection(
                    viewModel: libraryViewModel,
                    selectedRhythm: $selectedRhythm
                )
            }
            .padding(.bottom, 20)
        }
        .background(Color.nsDeepSpace)
        .onAppear {
            // Force update when view appears
            achievementService.objectWillChange.send()
        }
    }
}

struct HeaderSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Train smart, sync your rhythm")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                // Logo/Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.nsPulse.opacity(0.3), Color.nsNebula.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "waveform.path")
                        .font(.system(size: 28, weight: .light))
                        .foregroundColor(Color.nsPulse)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        default:
            return "Good Evening"
        }
    }
}

struct QuickActionsSection: View {
    @ObservedObject var achievementService: AchievementService
    @Binding var showingBuilder: Bool
    @Binding var showingGoalMetronome: Bool
    @Binding var showingStats: Bool
    @Binding var showingAchievements: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    QuickActionCard(
                        icon: "plus.circle.fill",
                        title: "Create",
                        subtitle: "New Rhythm",
                        color: Color.nsPulse,
                        action: { showingBuilder = true }
                    )
                    
                    QuickActionCard(
                        icon: "target",
                        title: "Goal",
                        subtitle: "Metronome",
                        color: Color.nsNebula,
                        action: { showingGoalMetronome = true }
                    )
                    
                    QuickActionCard(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Stats",
                        subtitle: "Progress",
                        color: Color.nsPulse,
                        action: { showingStats = true }
                    )
                    
                    QuickActionCard(
                        icon: "trophy.fill",
                        title: "Achievements",
                        subtitle: "\(achievementService.achievements.filter { $0.isUnlocked }.count) unlocked",
                        color: Color.nsNebula,
                        action: { showingAchievements = true }
                    )
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundColor(color)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(width: 140, height: 140)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.nsNebula.opacity(0.4))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatsSection: View {
    @ObservedObject var achievementService: AchievementService
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Progress")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
            
            HStack(spacing: 12) {
                HomeStatCard(
                    icon: "flame.fill",
                    value: "\(achievementService.progress.consecutiveDays)",
                    label: "Day Streak",
                    color: Color.nsPulse
                )
                
                HomeStatCard(
                    icon: "checkmark.circle.fill",
                    value: "\(achievementService.progress.totalSessions)",
                    label: "Sessions",
                    color: Color.nsNebula
                )
                
                HomeStatCard(
                    icon: "star.fill",
                    value: String(format: "%.0f", achievementService.progress.bestSyncScore),
                    label: "Best Sync %",
                    color: Color.nsPulse
                )
            }
            .padding(.horizontal, 20)
        }
    }
}

struct HomeStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}

struct RecentRhythmsSection: View {
    let rhythms: [TrainingRhythm]
    @Binding var selectedRhythm: TrainingRhythm?
    @ObservedObject var libraryViewModel: RhythmLibraryViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(rhythms.prefix(5)) { rhythm in
                        RecentRhythmCard(rhythm: rhythm) {
                            libraryViewModel.selectRhythm(rhythm)
                            selectedRhythm = rhythm
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct RecentRhythmCard: View {
    let rhythm: TrainingRhythm
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(rhythm.category.rawValue)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color.nsPulse)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.nsPulse.opacity(0.2))
                        )
                    
                    Spacer()
                }
                
                Text(rhythm.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Text(rhythm.phases.tempoString())
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(14)
            .frame(width: 160)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.nsNebula)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AllRhythmsSection: View {
    @ObservedObject var viewModel: RhythmLibraryViewModel
    @Binding var selectedRhythm: TrainingRhythm?
    @State private var showingNewFolder = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    CategoryButton(
                        title: "All",
                        isSelected: viewModel.selectedCategory == nil,
                        action: { viewModel.selectedCategory = nil }
                    )
                    
                    ForEach(RhythmCategory.allCases, id: \.self) { category in
                        CategoryButton(
                            title: category.rawValue,
                            isSelected: viewModel.selectedCategory == category,
                            action: { viewModel.selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal, 20)
            }
            
            // Folder filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FolderChip(
                        title: "All",
                        isSelected: viewModel.selectedFolderId == nil && !viewModel.showUnsorted,
                        action: {
                            viewModel.selectedFolderId = nil
                            viewModel.showUnsorted = false
                        }
                    )
                    FolderChip(
                        title: "Unsorted",
                        isSelected: viewModel.showUnsorted,
                        action: {
                            viewModel.selectedFolderId = nil
                            viewModel.showUnsorted = true
                        }
                    )

                    ForEach(viewModel.folders) { folder in
                        FolderChip(
                            title: folder.name,
                            isSelected: viewModel.selectedFolderId == folder.id,
                            action: {
                                viewModel.selectedFolderId = folder.id
                                viewModel.showUnsorted = false
                            }
                        )
                    }

                    Button(action: { showingNewFolder = true }) {
                        Image(systemName: "folder.badge.plus")
                            .foregroundColor(Color.nsPulse)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.nsNebula.opacity(0.3))
                            )
                    }
                }
                .padding(.horizontal, 20)
            }
            
            // Rhythms grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                ForEach(viewModel.filteredRhythms) { rhythm in
                    EnhancedRhythmCard(rhythm: rhythm) {
                        viewModel.selectRhythm(rhythm)
                        selectedRhythm = rhythm
                    }
                    .contextMenu {
                        Button("Unsorted") {
                            viewModel.assignRhythm(rhythm.id, to: nil)
                        }
                        ForEach(viewModel.folders) { folder in
                            Button(folder.name) {
                                viewModel.assignRhythm(rhythm.id, to: folder.id)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .sheet(isPresented: $showingNewFolder) {
            NewFolderView { name in
                viewModel.addFolder(name: name)
            }
        }
    }
}

struct EnhancedRhythmCard: View {
    let rhythm: TrainingRhythm
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(rhythm.category.rawValue)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.nsPulse)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.nsPulse.opacity(0.2))
                        )
                    
                    Spacer()
                    
                    if rhythm.useCount > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                            Text("\(rhythm.useCount)")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundColor(Color.nsPulse.opacity(0.8))
                    }
                }
                
                Text(rhythm.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                
                Text(rhythm.phases.tempoString())
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.5))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.nsNebula)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.nsPulse.opacity(0.3), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HomeView(
        libraryViewModel: RhythmLibraryViewModel(),
        achievementService: AchievementService(),
        selectedRhythm: .constant(nil),
        showingBuilder: .constant(false),
        showingGoalMetronome: .constant(false),
        showingStats: .constant(false),
        showingAchievements: .constant(false)
    )
}
