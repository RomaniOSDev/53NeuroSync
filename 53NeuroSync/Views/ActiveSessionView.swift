//
//  ActiveSessionView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct ActiveSessionView: View {
    @ObservedObject var viewModel: ActiveSessionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var showCancelConfirmation = false
    var onComplete: (SessionData) -> Void
    var onCancel: (() -> Void)?
    
    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top bar with cancel button and rep counter
                HStack {
                    // Cancel button
                    Button(action: {
                        if viewModel.isActive || viewModel.currentRep > 1 {
                            showCancelConfirmation = true
                        } else {
                            viewModel.cancelSession()
                            onCancel?()
                            dismiss()
                        }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Cancel")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(Color.nsNebula.opacity(0.5))
                        )
                    }
                    .padding(.leading, 20)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // Rep counter
                    Text("\(viewModel.currentRep)/\(viewModel.totalReps)")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.trailing, 30)
                        .padding(.top, 20)
                }
                
                Spacer()
                
                // Phase indicator
                VStack(spacing: 40) {
                    PhaseIndicator(
                        phase: viewModel.currentPhase,
                        progress: viewModel.phaseProgress,
                        timeLeft: viewModel.phaseTimeLeft
                    )
                    .opacity(viewModel.isVisualEnabled ? 1.0 : 0.15)
                    
                    Text(viewModel.currentPhase.rawValue)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(viewModel.isVisualEnabled ? 1.0 : 0.2)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.currentPhase)
                }
                
                Spacer()
                
                // Control button
                Button(action: {
                    if viewModel.isActive {
                        viewModel.pauseSession()
                    } else if viewModel.currentRep == 1 && !viewModel.isActive {
                        viewModel.startSession()
                    } else {
                        viewModel.resumeSession()
                    }
                }) {
                    Image(systemName: viewModel.isActive ? "pause.fill" : "play.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 70, height: 70)
                        .background(
                            Circle()
                                .fill(Color.nsPulse)
                        )
                }
                .padding(.bottom, 50)
            }
        }
        .navigationBarHidden(true)
        .onChange(of: viewModel.sessionCompleted) { completed in
            if completed {
                if let sessionData = viewModel.getSessionData() {
                    onComplete(sessionData)
                }
            }
        }
        .alert("Cancel Session?", isPresented: $showCancelConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("End Session", role: .destructive) {
                viewModel.cancelSession()
                onCancel?()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to end this session? Your progress will not be saved.")
        }
    }
}

struct PhaseIndicator: View {
    let phase: RhythmPhase
    let progress: Double
    let timeLeft: Double
    
    var body: some View {
        let phaseColor = (phase == .concentric) ? Color.nsPulse : Color.nsNebula
        let pulseScale = 0.85 + 0.15 * sin(progress * .pi * 2)
        let pulseOpacity = 0.7 + 0.3 * sin(progress * .pi * 2)
        
        ZStack {
            // Background circle
            Circle()
                .stroke(phaseColor.opacity(0.3), lineWidth: 8)
                .frame(width: 280, height: 280)
            
            // Progress circle with smooth animation
            Circle()
                .trim(from: 0, to: progress)
                .stroke(phaseColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 280, height: 280)
                .rotationEffect(.degrees(-90))
            
            // Pulsing center with smooth animation
            Circle()
                .fill(phaseColor)
                .frame(width: 200 * pulseScale, height: 200 * pulseScale)
                .opacity(pulseOpacity)
            
            // Time left with smooth transition
            Text(String(format: "%.1f", timeLeft))
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
                .contentTransition(.numericText())
        }
        .animation(.easeInOut(duration: 0.3), value: phase)
        .drawingGroup() // Optimize rendering for smooth 60fps
    }
}

#Preview {
    ActiveSessionView(
        viewModel: ActiveSessionViewModel(
            rhythm: TrainingRhythm(
                name: "Test",
                category: .strength,
                phases: RhythmPhases()
            ),
            settingsStore: SettingsStore()
        ),
        onComplete: { _ in },
        onCancel: nil
    )
}
