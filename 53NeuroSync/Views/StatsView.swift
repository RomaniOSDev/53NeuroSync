//
//  StatsView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct StatsView: View {
    @StateObject private var viewModel = StatsViewModel()

    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Text("Progress")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    HStack(spacing: 12) {
                        MetricCard(title: "Avg Sync", value: String(format: "%.1f%%", viewModel.averageSyncScore))
                        MetricCard(title: "Best Sync", value: String(format: "%.1f%%", viewModel.bestSyncScore))
                    }
                    .padding(.horizontal, 20)

                    MetricCard(title: "Phase Stability", value: String(format: "%.2fs", viewModel.phaseStability))
                        .padding(.horizontal, 20)

                    if !viewModel.recentSessions.isEmpty {
                        SectionHeader(title: "Recent Sessions")
                        VStack(spacing: 12) {
                            ForEach(viewModel.recentSessions) { session in
                                SessionRow(session: session)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    if !viewModel.perRhythmStats.isEmpty {
                        SectionHeader(title: "By Rhythm")
                        VStack(spacing: 12) {
                            ForEach(viewModel.perRhythmStats) { stat in
                                RhythmStatRow(stat: stat)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MetricCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color.nsPulse)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
    }
}

struct SessionRow: View {
    let session: SessionData

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.rhythmName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text(session.startTime, style: .date)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Text(String(format: "%.1f%%", session.syncScore))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color.nsPulse)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}

struct RhythmStatRow: View {
    let stat: RhythmStats

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(stat.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text("\(stat.sessionCount) sessions")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Text(String(format: "%.1f%%", stat.averageSync))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color.nsPulse)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}
