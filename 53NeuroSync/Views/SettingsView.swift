//
//  SettingsView.swift
//  53NeuroSync
//
//  Created by Роман Главацкий on 14.01.2026.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.nsDeepSpace.ignoresSafeArea()
            
            List {
                Section {
                    SettingsRow(
                        icon: "star.fill",
                        title: "Rate Us",
                        color: Color.nsPulse
                    ) {
                        rateApp()
                    }
                    
                    SettingsRow(
                        icon: "lock.shield.fill",
                        title: "Privacy Policy",
                        color: Color.nsNebula
                    ) {
                        openURL("https://www.termsfeed.com/live/3ce908b6-b512-408d-b5e7-6eea66c72a48")
                    }
                    
                    SettingsRow(
                        icon: "doc.text.fill",
                        title: "Terms of Service",
                        color: Color.nsNebula
                    ) {
                        openURL("https://www.termsfeed.com/live/657612a0-0b97-49bc-80f6-1056027453fb")
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    NavigationView {
        SettingsView()
    }
}
