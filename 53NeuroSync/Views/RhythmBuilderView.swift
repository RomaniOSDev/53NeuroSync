//
//  RhythmBuilderView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct RhythmBuilderView: View {
    @StateObject private var viewModel = RhythmBuilderViewModel()
    @Environment(\.dismiss) var dismiss
    let folders: [RhythmFolder]
    @State private var selectedFolderId: UUID? = nil
    var onSave: (TrainingRhythm, UUID?) -> Void
    
    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Preview
                    VStack(spacing: 20) {
                        Text("Preview")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        PhasePreviewIndicator(
                            phase: viewModel.previewPhase,
                            progress: viewModel.previewProgress
                        )
                    }
                    .padding(.top, 20)
                    
                    // Rhythm name, category, folder
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Rhythm Name")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        TextField("Enter rhythm name", text: $viewModel.rhythmName)
                            .textFieldStyle(NeuroSyncTextFieldStyle())
                        
                        Text("Category")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 8)
                        
                        Picker("Category", selection: $viewModel.selectedCategory) {
                            ForEach(RhythmCategory.allCases, id: \.self) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .background(Color.nsNebula)

                        Text("Folder")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 8)

                        Picker("Folder", selection: $selectedFolderId) {
                            Text("Unsorted").tag(UUID?.none)
                            ForEach(folders) { folder in
                                Text(folder.name).tag(Optional(folder.id))
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    .padding(.horizontal, 20)
                    
                    // Phase sliders
                    VStack(spacing: 24) {
                        PhaseSlider(
                            title: "Eccentric",
                            subtitle: "Lower",
                            value: $viewModel.eccentric,
                            color: Color.nsNebula,
                            range: 0.5...10.0
                        )
                        
                        PhaseSlider(
                            title: "Pause Bottom",
                            subtitle: "Hold at bottom",
                            value: $viewModel.pauseBottom,
                            color: Color.nsNebula.opacity(0.7),
                            range: 0.0...5.0
                        )
                        
                        PhaseSlider(
                            title: "Concentric",
                            subtitle: "Explode!",
                            value: $viewModel.concentric,
                            color: Color.nsPulse,
                            range: 0.5...10.0
                        )
                        
                        PhaseSlider(
                            title: "Pause Top",
                            subtitle: "Hold at top",
                            value: $viewModel.pauseTop,
                            color: Color.nsNebula.opacity(0.7),
                            range: 0.0...5.0
                        )
                    }
                    .padding(.horizontal, 20)
                    .onChange(of: viewModel.eccentric) { _ in
                        viewModel.startPreview()
                    }
                    .onChange(of: viewModel.pauseBottom) { _ in
                        viewModel.startPreview()
                    }
                    .onChange(of: viewModel.concentric) { _ in
                        viewModel.startPreview()
                    }
                    .onChange(of: viewModel.pauseTop) { _ in
                        viewModel.startPreview()
                    }
                    
                    // Tempo display
                    VStack(spacing: 8) {
                        Text("Tempo")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text(viewModel.phases.tempoString())
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.nsPulse)
                    }
                    .padding(.vertical, 20)
                    
                    // Save button
                    Button(action: {
                        let rhythm = viewModel.saveRhythm()
                        onSave(rhythm, selectedFolderId)
                        dismiss()
                    }) {
                        Text("Save Rhythm")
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
        .navigationTitle("Build Rhythm")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PhaseSlider: View {
    let title: String
    let subtitle: String
    @Binding var value: Double
    let color: Color
    let range: ClosedRange<Double>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Text(String(format: "%.1fs", value))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(color)
                    .frame(width: 60, alignment: .trailing)
            }
            
            Slider(value: $value, in: range)
                .tint(color)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.nsNebula.opacity(0.3))
        )
    }
}

struct PhasePreviewIndicator: View {
    let phase: RhythmPhase
    let progress: Double
    
    var body: some View {
        let phaseColor = (phase == .concentric) ? Color.nsPulse : Color.nsNebula
        
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(phaseColor.opacity(0.2))
                .frame(width: 200, height: 200)
            
            RoundedRectangle(cornerRadius: 20)
                .fill(phaseColor)
                .frame(
                    width: 200 * (0.7 + 0.3 * sin(progress * .pi * 2)),
                    height: 200 * (0.7 + 0.3 * sin(progress * .pi * 2))
                )
                .opacity(0.8 + 0.2 * sin(progress * .pi * 2))
            
            Text(phase.rawValue)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

struct NeuroSyncTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.nsNebula.opacity(0.3))
            )
            .foregroundColor(.white)
    }
}

#Preview {
    NavigationView {
        RhythmBuilderView(folders: [], onSave: { _, _ in })
    }
}
