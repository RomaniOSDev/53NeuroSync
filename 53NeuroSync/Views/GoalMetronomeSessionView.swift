//
//  GoalMetronomeSessionView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct GoalMetronomeSessionView: View {
    @StateObject var viewModel: GoalMetronomeSessionViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            VStack(spacing: 16) {
                HStack {
                    Text("Set \(viewModel.currentSet)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                if viewModel.isResting {
                    RestView(
                        timeLeft: viewModel.restTimeLeft,
                        onSkip: { viewModel.skipRest() }
                    )
                } else {
                    ActiveSessionView(
                        viewModel: viewModel.activeSessionViewModel,
                        onComplete: { session in
                            viewModel.handleSetCompletion(session)
                        }
                    )
                }
            }
        }
        .onChange(of: viewModel.goalCompleted) { completed in
            if completed {
                dismiss()
            }
        }
    }
}

struct RestView: View {
    let timeLeft: Int
    let onSkip: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Rest")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)

            Text("\(timeLeft)s")
                .font(.system(size: 64, weight: .bold))
                .foregroundColor(Color.nsPulse)

            Button(action: onSkip) {
                Text("Skip Rest")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.nsNebula)
                    )
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 80)
    }
}
