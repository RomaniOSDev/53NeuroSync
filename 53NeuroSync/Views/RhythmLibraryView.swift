//
//  RhythmLibraryView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct RhythmLibraryView: View {
    @ObservedObject var viewModel: RhythmLibraryViewModel
    @Binding var selectedRhythm: TrainingRhythm?
    @State private var showingNewFolder = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    CategoryButton(
                        title: "All",
                        isSelected: viewModel.selectedCategory == nil,
                        action: { viewModel.selectedCategory = nil }
                    )
                    
                    ForEach(RhythmCategory.allCases, id: \.self) { category in
                        CategoryButton(
                            title: category.rawValue,
                            isSelected: viewModel.selectedCategory == category,
                            action: { viewModel.selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Color.nsDeepSpace)

            // Folder filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FolderChip(
                        title: "All",
                        isSelected: viewModel.selectedFolderId == nil && !viewModel.showUnsorted,
                        action: {
                            viewModel.selectedFolderId = nil
                            viewModel.showUnsorted = false
                        }
                    )
                    FolderChip(
                        title: "Unsorted",
                        isSelected: viewModel.showUnsorted,
                        action: {
                            viewModel.selectedFolderId = nil
                            viewModel.showUnsorted = true
                        }
                    )

                    ForEach(viewModel.folders) { folder in
                        FolderChip(
                            title: folder.name,
                            isSelected: viewModel.selectedFolderId == folder.id,
                            action: {
                                viewModel.selectedFolderId = folder.id
                                viewModel.showUnsorted = false
                            }
                        )
                    }

                    Button(action: { showingNewFolder = true }) {
                        Image(systemName: "folder.badge.plus")
                            .foregroundColor(Color.nsPulse)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.nsNebula.opacity(0.3))
                            )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
            .background(Color.nsDeepSpace)
            
            // Rhythms grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 16),
                    GridItem(.flexible(), spacing: 16)
                ], spacing: 16) {
                    ForEach(viewModel.filteredRhythms) { rhythm in
                        RhythmCard(rhythm: rhythm) {
                            viewModel.selectRhythm(rhythm)
                            selectedRhythm = rhythm
                        }
                        .contextMenu {
                            Button("Unsorted") {
                                viewModel.assignRhythm(rhythm.id, to: nil)
                            }
                            ForEach(viewModel.folders) { folder in
                                Button(folder.name) {
                                    viewModel.assignRhythm(rhythm.id, to: folder.id)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.nsDeepSpace)
        }
        .background(Color.nsDeepSpace)
        .searchable(text: $viewModel.searchText, placement: .navigationBarDrawer(displayMode: .always))
        .sheet(isPresented: $showingNewFolder) {
            NewFolderView { name in
                viewModel.addFolder(name: name)
            }
        }
    }
}


struct RhythmCard: View {
    let rhythm: TrainingRhythm
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(rhythm.category.rawValue)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color.nsPulse)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.nsPulse.opacity(0.2))
                        )
                    
                    Spacer()
                }
                
                Text(rhythm.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.leading)
                
                Text(rhythm.phases.tempoString())
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.5))
                
                if rhythm.useCount > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 10))
                        Text("Used \(rhythm.useCount)x")
                            .font(.system(size: 11))
                    }
                    .foregroundColor(Color.white.opacity(0.4))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.nsNebula)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}


#Preview {
    RhythmLibraryView(viewModel: RhythmLibraryViewModel(), selectedRhythm: .constant(nil))
}
