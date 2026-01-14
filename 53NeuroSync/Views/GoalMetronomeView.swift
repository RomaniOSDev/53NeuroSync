//
//  GoalMetronomeView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct GoalMetronomeView: View {
    @ObservedObject var libraryViewModel: RhythmLibraryViewModel
    @ObservedObject var settingsStore: SettingsStore
    @State private var config = GoalMetronomeConfig.default
    @State private var selectedRhythmId: UUID? = nil
    @State private var showSession = false

    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    Text("Goal Metronome")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Rhythm")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))

                        Picker("Rhythm", selection: $selectedRhythmId) {
                            Text("Select Rhythm").tag(Optional<UUID>.none)
                            ForEach(libraryViewModel.allRhythms) { rhythm in
                                Text(rhythm.name).tag(Optional(rhythm.id))
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    .padding(.horizontal, 20)

                    StepperCard(title: "Sets", value: $config.sets, range: 1...10)
                        .padding(.horizontal, 20)
                    StepperCard(title: "Reps per Set", value: $config.repsPerSet, range: 1...30)
                        .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Rest (seconds)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        Slider(value: Binding(
                            get: { Double(config.restSeconds) },
                            set: { config.restSeconds = Int($0) }
                        ), in: 15...180, step: 5)
                        .tint(Color.nsPulse)
                        Text("\(config.restSeconds)s")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.nsNebula.opacity(0.3)))
                    .padding(.horizontal, 20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tempo Increase per Set (%)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        Slider(value: $config.tempoIncreasePercent, in: 0...15, step: 1)
                            .tint(Color.nsPulse)
                        Text("\(Int(config.tempoIncreasePercent))%")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.nsNebula.opacity(0.3)))
                    .padding(.horizontal, 20)

                    Button(action: { showSession = true }) {
                        Text("Start Session")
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
                    .disabled(selectedRhythmId == nil)
                }
            }
        }
        .onAppear {
            if selectedRhythmId == nil {
                selectedRhythmId = libraryViewModel.allRhythms.first?.id
            }
        }
        .fullScreenCover(isPresented: $showSession) {
            if let rhythm = libraryViewModel.allRhythms.first(where: { $0.id == selectedRhythmId }) {
                GoalMetronomeSessionView(
                    viewModel: GoalMetronomeSessionViewModel(
                        baseRhythm: rhythm,
                        config: config,
                        settingsStore: settingsStore
                    )
                )
            }
        }
    }
}

struct StepperCard: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Stepper(value: $value, in: range) {
                Text("\(value)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.nsNebula.opacity(0.3)))
    }
}
