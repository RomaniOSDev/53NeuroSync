//
//  SessionInsightView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct SessionInsightView: View {
    @StateObject var viewModel: SessionInsightViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Sync Score
                    VStack(spacing: 16) {
                        Text("Sync Score")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("\(viewModel.syncScoreFormatted)%")
                            .font(.system(size: 64, weight: .bold))
                            .foregroundColor(Color.nsPulse)
                        
                        Text("Perfect timing window: ±0.3s")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.top, 40)
                    
                    // Session info
                    VStack(spacing: 20) {
                        InfoRow(title: "Rhythm", value: viewModel.sessionData.rhythmName)
                        InfoRow(title: "Reps", value: "\(viewModel.sessionData.totalReps)")
                        InfoRow(title: "Duration", value: viewModel.durationFormatted)
                    }
                    .padding(.horizontal, 20)
                    
                    // Rhythm visualization
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Rhythm Sync")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                        
                        RhythmSyncChart(phaseTimings: viewModel.sessionData.phaseTimings)
                            .frame(height: 200)
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 20)
                    
                    // History
                    if !viewModel.getRhythmSessions().isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("History")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                            
                            ForEach(viewModel.getRhythmSessions().prefix(5)) { session in
                                HistoryRow(session: session)
                                    .padding(.horizontal, 20)
                            }
                        }
                        .padding(.top, 20)
                    }
                    
                    // Done button
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.nsPulse)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Session Analysis")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}

struct RhythmSyncChart: View {
    let phaseTimings: [PhaseTiming]
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
            
            if phaseTimings.isEmpty {
                Text("No timing data")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
            } else {
                // Simple visualization
                GeometryReader { geometry in
                    let width = geometry.size.width
                    let height = geometry.size.height
                    let maxDeviation = phaseTimings.map { $0.deviation }.max() ?? 1.0
                    
                    Path { path in
                        // Ideal rhythm line (straight)
                        path.move(to: CGPoint(x: 0, y: height / 2))
                        path.addLine(to: CGPoint(x: width, y: height / 2))
                    }
                    .stroke(Color.nsNebula, lineWidth: 2)
                    
                    // Actual timing deviations
                    ForEach(Array(phaseTimings.enumerated()), id: \.offset) { index, timing in
                        let x = CGFloat(index) / CGFloat(max(phaseTimings.count - 1, 1)) * width
                        let deviationY = timing.deviation / maxDeviation * (height / 2)
                        let y = height / 2 + (timing.deviation > 0.3 ? deviationY : -deviationY)
                        
                        Circle()
                            .fill(timing.deviation <= 0.3 ? Color.nsPulse : Color.red.opacity(0.7))
                            .frame(width: 6, height: 6)
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
}

struct HistoryRow: View {
    let session: SessionData
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.rhythmName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(session.startTime, style: .date)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.5))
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

#Preview {
    NavigationView {
        SessionInsightView(
            viewModel: SessionInsightViewModel(
                sessionData: SessionData(
                    rhythmId: UUID(),
                    rhythmName: "Test Rhythm",
                    startTime: Date(),
                    endTime: Date().addingTimeInterval(300),
                    totalReps: 12,
                    syncScore: 85.5,
                    phaseTimings: []
                )
            )
        )
    }
}
