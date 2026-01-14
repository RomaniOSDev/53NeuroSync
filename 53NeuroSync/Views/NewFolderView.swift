//
//  NewFolderView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI

struct NewFolderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var folderName: String = ""
    var onSave: (String) -> Void

    var body: some View {
        NavigationView {
            ZStack {
                Color.nsDeepSpace.ignoresSafeArea()
                VStack(spacing: 20) {
                    TextField("Folder name", text: $folderName)
                        .textFieldStyle(NeuroSyncTextFieldStyle())
                        .padding(.horizontal, 20)

                    Button(action: {
                        let trimmed = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        onSave(trimmed)
                        dismiss()
                    }) {
                        Text("Create Folder")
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
                }
            }
            .navigationTitle("New Folder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color.nsPulse)
                }
            }
        }
    }
}
