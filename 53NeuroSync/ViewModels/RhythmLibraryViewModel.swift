//
//  RhythmLibraryViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class RhythmLibraryViewModel: ObservableObject {
    @Published var selectedCategory: RhythmCategory? = nil
    @Published var searchText: String = ""
    @Published var folders: [RhythmFolder] = []
    @Published var selectedFolderId: UUID? = nil
    @Published var showUnsorted: Bool = false

    private let customRhythmsKey = "neurosync_custom_rhythms"
    private let foldersKey = "neurosync_folders"
    private var presetRhythms: [TrainingRhythm] = []
    @Published private var customRhythms: [TrainingRhythm] = []

    init() {
        loadPresetRhythms()
        loadUserData()
    }

    private func loadPresetRhythms() {
        presetRhythms = [
            // Strength rhythms
            TrainingRhythm(name: "4-0-2-0 Tempo", category: .strength, phases: RhythmPhases(eccentric: 4.0, pauseBottom: 0.0, concentric: 2.0, pauseTop: 0.0)),
            TrainingRhythm(name: "2-1-1-0 Tempo", category: .strength, phases: RhythmPhases(eccentric: 2.0, pauseBottom: 1.0, concentric: 1.0, pauseTop: 0.0)),
            TrainingRhythm(name: "3-1-1-1 Tempo", category: .strength, phases: RhythmPhases(eccentric: 3.0, pauseBottom: 1.0, concentric: 1.0, pauseTop: 1.0)),
            TrainingRhythm(name: "5-0-1-0 Tempo", category: .strength, phases: RhythmPhases(eccentric: 5.0, pauseBottom: 0.0, concentric: 1.0, pauseTop: 0.0)),
            
            // Yoga rhythms
            TrainingRhythm(name: "Inhale-5-Exhale-5", category: .yoga, phases: RhythmPhases(eccentric: 5.0, pauseBottom: 0.0, concentric: 5.0, pauseTop: 0.0)),
            TrainingRhythm(name: "Inhale-4-Hold-4-Exhale-4", category: .yoga, phases: RhythmPhases(eccentric: 4.0, pauseBottom: 4.0, concentric: 4.0, pauseTop: 0.0)),
            TrainingRhythm(name: "Slow Flow", category: .yoga, phases: RhythmPhases(eccentric: 6.0, pauseBottom: 2.0, concentric: 6.0, pauseTop: 2.0)),
            
            // Breath rhythms
            TrainingRhythm(name: "Box Breathing 4-4-4-4", category: .breath, phases: RhythmPhases(eccentric: 4.0, pauseBottom: 4.0, concentric: 4.0, pauseTop: 4.0)),
            TrainingRhythm(name: "Box Breathing 5-5-5-5", category: .breath, phases: RhythmPhases(eccentric: 5.0, pauseBottom: 5.0, concentric: 5.0, pauseTop: 5.0)),
            TrainingRhythm(name: "Calm 6-2-6-2", category: .breath, phases: RhythmPhases(eccentric: 6.0, pauseBottom: 2.0, concentric: 6.0, pauseTop: 2.0)),
            
            // Cardio rhythms
            TrainingRhythm(name: "Running Pace", category: .cardio, phases: RhythmPhases(eccentric: 1.0, pauseBottom: 0.0, concentric: 1.0, pauseTop: 0.0)),
            TrainingRhythm(name: "Burpee Tempo", category: .cardio, phases: RhythmPhases(eccentric: 2.0, pauseBottom: 0.5, concentric: 1.5, pauseTop: 0.5))
        ]
    }

    private func loadUserData() {
        if let data = UserDefaults.standard.data(forKey: customRhythmsKey),
           let decoded = try? JSONDecoder().decode([TrainingRhythm].self, from: data) {
            customRhythms = decoded
        }

        if let data = UserDefaults.standard.data(forKey: foldersKey),
           let decoded = try? JSONDecoder().decode([RhythmFolder].self, from: data) {
            folders = decoded
        } else {
            folders = [
                RhythmFolder(name: "My Favorites"),
                RhythmFolder(name: "Warm-up"),
                RhythmFolder(name: "Recovery")
            ]
        }
    }

    private func saveUserData() {
        if let data = try? JSONEncoder().encode(customRhythms) {
            UserDefaults.standard.set(data, forKey: customRhythmsKey)
        }
        if let data = try? JSONEncoder().encode(folders) {
            UserDefaults.standard.set(data, forKey: foldersKey)
        }
    }

    var allRhythms: [TrainingRhythm] {
        presetRhythms + customRhythms
    }

    var filteredRhythms: [TrainingRhythm] {
        var results = allRhythms

        if let category = selectedCategory {
            results = results.filter { $0.category == category }
        }

        if showUnsorted {
            let allFolderIds = Set(folders.flatMap { $0.rhythmIds })
            results = results.filter { !allFolderIds.contains($0.id) }
        } else if let folderId = selectedFolderId,
                  let folder = folders.first(where: { $0.id == folderId }) {
            let ids = Set(folder.rhythmIds)
            results = results.filter { ids.contains($0.id) }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            results = results.filter {
                $0.name.lowercased().contains(query) ||
                $0.phases.tempoString().contains(query)
            }
        }

        return results
    }

    func selectRhythm(_ rhythm: TrainingRhythm) {
        if let index = presetRhythms.firstIndex(where: { $0.id == rhythm.id }) {
            presetRhythms[index].lastUsed = Date()
            presetRhythms[index].useCount += 1
        }
        if let index = customRhythms.firstIndex(where: { $0.id == rhythm.id }) {
            customRhythms[index].lastUsed = Date()
            customRhythms[index].useCount += 1
            saveUserData()
        }
    }

    func addCustomRhythm(_ rhythm: TrainingRhythm, to folderId: UUID?) {
        customRhythms.append(rhythm)
        if let folderId = folderId,
           let index = folders.firstIndex(where: { $0.id == folderId }) {
            folders[index].rhythmIds.append(rhythm.id)
        }
        saveUserData()
    }

    func addFolder(name: String) {
        let folder = RhythmFolder(name: name)
        folders.append(folder)
        saveUserData()
    }

    func assignRhythm(_ rhythmId: UUID, to folderId: UUID?) {
        for index in folders.indices {
            folders[index].rhythmIds.removeAll { $0 == rhythmId }
        }
        if let folderId = folderId,
           let index = folders.firstIndex(where: { $0.id == folderId }) {
            folders[index].rhythmIds.append(rhythmId)
        }
        saveUserData()
    }

    var recentRhythms: [TrainingRhythm] {
        allRhythms
            .filter { $0.lastUsed != nil }
            .sorted { ($0.lastUsed ?? Date.distantPast) > ($1.lastUsed ?? Date.distantPast) }
            .prefix(5)
            .map { $0 }
    }
}
