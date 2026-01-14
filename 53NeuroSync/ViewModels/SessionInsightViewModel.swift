//
//  SessionInsightViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

class SessionInsightViewModel: ObservableObject {
    @Published var sessionData: SessionData
    @Published var allSessions: [SessionData] = []
    
    init(sessionData: SessionData) {
        self.sessionData = sessionData
        loadAllSessions()
    }
    
    private func loadAllSessions() {
        // Load from UserDefaults or CoreData in future
        if let data = UserDefaults.standard.data(forKey: "savedSessions"),
           let sessions = try? JSONDecoder().decode([SessionData].self, from: data) {
            allSessions = sessions
        }
        allSessions.append(sessionData)
        saveAllSessions()
    }
    
    private func saveAllSessions() {
        if let data = try? JSONEncoder().encode(allSessions) {
            UserDefaults.standard.set(data, forKey: "savedSessions")
        }
    }
    
    var syncScoreFormatted: String {
        String(format: "%.1f", sessionData.syncScore)
    }
    
    var durationFormatted: String {
        let duration = sessionData.endTime.timeIntervalSince(sessionData.startTime)
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func getRhythmSessions() -> [SessionData] {
        allSessions.filter { $0.rhythmId == sessionData.rhythmId }
            .sorted { $0.startTime > $1.startTime }
    }
}
