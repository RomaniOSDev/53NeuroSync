//
//  StatsViewModel.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import Foundation
import Combine

struct RhythmStats: Identifiable {
    let id: UUID
    let name: String
    let averageSync: Double
    let sessionCount: Int
}

final class StatsViewModel: ObservableObject {
    @Published var sessions: [SessionData] = []

    private let storageKey = "savedSessions"

    init() {
        loadSessions()
    }

    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([SessionData].self, from: data) {
            sessions = decoded.sorted { $0.startTime > $1.startTime }
        }
    }

    var averageSyncScore: Double {
        guard !sessions.isEmpty else { return 0 }
        let sum = sessions.map { $0.syncScore }.reduce(0, +)
        return sum / Double(sessions.count)
    }

    var bestSyncScore: Double {
        sessions.map { $0.syncScore }.max() ?? 0
    }

    var phaseStability: Double {
        let deviations = sessions.compactMap { session -> Double? in
            let values = session.phaseTimings.map { $0.deviation }
            guard !values.isEmpty else { return nil }
            return standardDeviation(values)
        }
        guard !deviations.isEmpty else { return 0 }
        return deviations.reduce(0, +) / Double(deviations.count)
    }

    var recentSessions: [SessionData] {
        Array(sessions.prefix(10))
    }

    var perRhythmStats: [RhythmStats] {
        let grouped = Dictionary(grouping: sessions, by: { $0.rhythmId })
        return grouped.compactMap { key, value in
            guard let name = value.first?.rhythmName else { return nil }
            let avg = value.map { $0.syncScore }.reduce(0, +) / Double(value.count)
            return RhythmStats(id: key, name: name, averageSync: avg, sessionCount: value.count)
        }
        .sorted { $0.averageSync > $1.averageSync }
    }

    private func standardDeviation(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let variance = values.map { pow($0 - mean, 2) }.reduce(0, +) / Double(values.count - 1)
        return sqrt(variance)
    }
}
