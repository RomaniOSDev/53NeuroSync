//
//  ContentView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedRhythm: TrainingRhythm?
    @State private var showingBuilder = false
    @State private var showingSession = false
    @State private var showingInsight = false
    @State private var showingSettings = false
    @State private var showingGoalMetronome = false
    @State private var showingStats = false
    @State private var showingAchievements = false
    @State private var sessionData: SessionData?
    @State private var showOnboarding = false
    @StateObject private var libraryViewModel = RhythmLibraryViewModel()
    @StateObject private var settingsStore = SettingsStore()
    @StateObject private var achievementService = AchievementService()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nsDeepSpace.ignoresSafeArea()
                
                HomeView(
                    libraryViewModel: libraryViewModel,
                    achievementService: achievementService,
                    selectedRhythm: $selectedRhythm,
                    showingBuilder: $showingBuilder,
                    showingGoalMetronome: $showingGoalMetronome,
                    showingStats: $showingStats,
                    showingAchievements: $showingAchievements
                )
                .onChange(of: selectedRhythm) { rhythm in
                    if rhythm != nil {
                        showingSession = true
                    }
                }
            }
            .navigationTitle("NeuroSync")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $libraryViewModel.searchText, placement: .navigationBarDrawer(displayMode: .always))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(Color.nsPulse)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAchievements = true
                    }) {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(Color.nsPulse)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingStats = true
                    }) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .foregroundColor(Color.nsPulse)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingGoalMetronome = true
                    }) {
                        Image(systemName: "target")
                            .foregroundColor(Color.nsPulse)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingBuilder = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(Color.nsPulse)
                    }
                }
            }
            .sheet(isPresented: $showingBuilder) {
                NavigationView {
                    RhythmBuilderView(folders: libraryViewModel.folders) { rhythm, folderId in
                        libraryViewModel.addCustomRhythm(rhythm, to: folderId)
                        achievementService.recordCustomRhythmCreated()
                    }
                }
            }
            .fullScreenCover(isPresented: $showingSession) {
                if let rhythm = selectedRhythm {
                    NavigationView {
                        ActiveSessionView(
                            viewModel: ActiveSessionViewModel(
                                rhythm: rhythm,
                                totalReps: 12,
                                settingsStore: settingsStore
                            ),
                            onComplete: { data in
                                sessionData = data
                                
                                // Record achievement progress before clearing selectedRhythm
                                achievementService.recordSession(data)
                                if let rhythm = selectedRhythm {
                                    achievementService.recordCategoryUsed(rhythm.category)
                                }
                                
                                showingSession = false
                                showingInsight = true
                                selectedRhythm = nil
                            },
                            onCancel: {
                                showingSession = false
                                selectedRhythm = nil
                            }
                        )
                    }
                }
            }
            .sheet(isPresented: $showingInsight) {
                if let data = sessionData {
                    NavigationView {
                        SessionInsightView(
                            viewModel: SessionInsightViewModel(sessionData: data)
                        )
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                NavigationView {
                    SettingsView()
                }
            }
            .fullScreenCover(isPresented: $showOnboarding) {
                OnboardingView(isPresented: $showOnboarding)
            }
            .onAppear {
                checkOnboardingStatus()
            }
            .sheet(isPresented: $showingGoalMetronome) {
                NavigationView {
                    GoalMetronomeView(
                        libraryViewModel: libraryViewModel,
                        settingsStore: settingsStore
                    )
                }
            }
            .sheet(isPresented: $showingStats) {
                NavigationView {
                    StatsView()
                }
            }
            .sheet(isPresented: $showingAchievements) {
                NavigationView {
                    AchievementsView(
                        viewModel: AchievementsViewModel(achievementService: achievementService)
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func checkOnboardingStatus() {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        if !hasCompletedOnboarding {
            showOnboarding = true
        }
    }
}

#Preview {
    ContentView()
}
