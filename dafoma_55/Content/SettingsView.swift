//
//  SettingsView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(hex: "#2490ad"),
                        Color(hex: "#3c166d"),
                        Color(hex: "#1a2962")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Player Section
                        SettingsSection(title: "Player") {
                            VStack(spacing: 15) {
                                SettingsRow(
                                    title: "Player Name",
                                    subtitle: viewModel.playerName,
                                    icon: "person.fill"
                                ) {
                                    viewModel.showNameChangeAlert()
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Statistics")
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                                    
                                    Text(viewModel.playerStats)
                                        .font(.caption)
                                        .foregroundColor(Color(hex: "#fbaa1a"))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 15)
                            }
                        }
                        
                        // Game Settings Section
                        SettingsSection(title: "Game Settings") {
                            VStack(spacing: 15) {
                                // Difficulty Setting
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "gauge")
                                            .foregroundColor(Color(hex: "#fbaa1a"))
                                        Text("Difficulty")
                                            .foregroundColor(Color(hex: "#f7f7f7"))
                                        Spacer()
                                    }
                                    
                                    Text(viewModel.difficultyDescription)
                                        .font(.caption)
                                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
                                    
                                    Picker("Difficulty", selection: $viewModel.preferredDifficulty) {
                                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                                            Text(difficulty.rawValue).tag(difficulty)
                                        }
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                    .onChange(of: viewModel.preferredDifficulty) { difficulty in
                                        viewModel.updatePreferredDifficulty(difficulty)
                                    }
                                }
                                .padding(.horizontal, 15)
                                
                                Divider()
                                    .background(Color(hex: "#f7f7f7").opacity(0.2))
                                
                                // Ball Sensitivity
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "hand.tap")
                                            .foregroundColor(Color(hex: "#fbaa1a"))
                                        Text("Ball Sensitivity")
                                            .foregroundColor(Color(hex: "#f7f7f7"))
                                        Spacer()
                                        Text(viewModel.sensitivityText)
                                            .font(.caption)
                                            .foregroundColor(Color(hex: "#fbaa1a"))
                                    }
                                    
                                    Slider(
                                        value: $viewModel.ballSensitivity,
                                        in: 0.1...2.0,
                                        step: 0.1
                                    ) {
                                        Text("Sensitivity")
                                    } onEditingChanged: { _ in
                                        viewModel.updateBallSensitivity(viewModel.ballSensitivity)
                                    }
                                    .accentColor(Color(hex: "#fbaa1a"))
                                }
                                .padding(.horizontal, 15)
                            }
                        }
                        
                        // Audio & Haptics Section
                        SettingsSection(title: "Audio & Haptics") {
                            VStack(spacing: 15) {
                                SettingsToggle(
                                    title: "Sound Effects",
                                    subtitle: "Game sounds and music",
                                    icon: "speaker.wave.2.fill",
                                    isOn: $viewModel.soundEnabled
                                ) {
                                    viewModel.updateSoundEnabled(viewModel.soundEnabled)
                                }
                                
                                Divider()
                                    .background(Color(hex: "#f7f7f7").opacity(0.2))
                                
                                SettingsToggle(
                                    title: "Haptic Feedback",
                                    subtitle: "Vibration on interactions",
                                    icon: "iphone.radiowaves.left.and.right",
                                    isOn: $viewModel.hapticEnabled
                                ) {
                                    viewModel.updateHapticEnabled(viewModel.hapticEnabled)
                                }
                            }
                        }
                        
                        // Data Management Section
                        SettingsSection(title: "Data Management") {
                            VStack(spacing: 15) {
                                SettingsRow(
                                    title: "Reset Game Data",
                                    subtitle: "Clear scores and statistics",
                                    icon: "trash.fill",
                                    isDestructive: true
                                ) {
                                    viewModel.showResetAlert()
                                }
                                
                                Divider()
                                    .background(Color(hex: "#f7f7f7").opacity(0.2))
                                
                                SettingsRow(
                                    title: "Reset Onboarding",
                                    subtitle: "Show tutorial again",
                                    icon: "arrow.clockwise"
                                ) {
                                    viewModel.resetOnboarding()
                                }
                            }
                        }
                        
                        // App Info Section
                        SettingsSection(title: "About") {
                            VStack(spacing: 15) {
                                HStack {
                                    Image(systemName: "info.circle.fill")
                                        .foregroundColor(Color(hex: "#fbaa1a"))
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("ColorBounce QuestPlin")
                                            .foregroundColor(Color(hex: "#f7f7f7"))
                                            .font(.subheadline)
                                        
                                        Text(viewModel.appVersionText)
                                            .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
                                            .font(.caption)
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.horizontal, 15)
                            }
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") {
                    viewModel.saveSettings()
                    dismiss()
                }
                .foregroundColor(Color(hex: "#fbaa1a"))
                .font(.system(size: 17, weight: .semibold))
                }
            }
        }
        .alert("Change Player Name", isPresented: $viewModel.showingNameAlert) {
            TextField("Enter name", text: $viewModel.tempPlayerName)
                .textInputAutocapitalization(.words)
            
            Button("Cancel") {
                viewModel.cancelNameChange()
            }
            
            Button("Save") {
                viewModel.confirmNameChange()
            }
            .disabled(!viewModel.isPlayerNameValid)
        } message: {
            Text("Enter a name (1-20 characters)")
        }
        .alert("Reset Game Data", isPresented: $viewModel.showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            
            Button("Reset", role: .destructive) {
                viewModel.resetGameData()
            }
        } message: {
            Text("This will permanently delete all your scores and statistics. This action cannot be undone.")
        }
    }
}

// MARK: - Settings Components
struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.headline)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#fbaa1a"))
                .padding(.horizontal, 15)
            
            VStack(spacing: 0) {
                content
            }
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.3))
            )
        }
    }
}

struct SettingsRow: View {
    let title: String
    let subtitle: String?
    let icon: String
    let isDestructive: Bool
    let action: () -> Void
    
    init(
        title: String,
        subtitle: String? = nil,
        icon: String,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.isDestructive = isDestructive
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .foregroundColor(isDestructive ? Color(hex: "#f0048d") : Color(hex: "#fbaa1a"))
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .foregroundColor(isDestructive ? Color(hex: "#f0048d") : Color(hex: "#f7f7f7"))
                        .font(.subheadline)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
                            .font(.caption)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.5))
                    .font(.caption)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SettingsToggle: View {
    let title: String
    let subtitle: String?
    let icon: String
    @Binding var isOn: Bool
    let onChange: () -> Void
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: "#fbaa1a"))
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                    .font(.subheadline)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
                        .font(.caption)
                }
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#fbaa1a")))
                .onChange(of: isOn) { _ in
                    onChange()
                }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
    }
}

#Preview {
    SettingsView()
}
