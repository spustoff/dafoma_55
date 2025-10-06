//
//  SettingsViewModel.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class SettingsViewModel: ObservableObject {
    @Published var soundEnabled: Bool = true
    @Published var hapticEnabled: Bool = true
    @Published var ballSensitivity: Double = 1.0
    @Published var preferredDifficulty: Difficulty = .easy
    @Published var playerName: String = "Player"
    @Published var showingResetAlert: Bool = false
    @Published var showingNameAlert: Bool = false
    @Published var tempPlayerName: String = ""
    
    private let appStorageManager = AppStorageManager.shared
    private let scoreStorage = ScoreStorage()
    
    init() {
        loadSettings()
    }
    
    private func loadSettings() {
        soundEnabled = appStorageManager.soundEnabled
        hapticEnabled = appStorageManager.hapticEnabled
        ballSensitivity = appStorageManager.ballSensitivity
        preferredDifficulty = appStorageManager.preferredDifficulty
        playerName = appStorageManager.playerName
        tempPlayerName = playerName
    }
    
    func saveSettings() {
        appStorageManager.soundEnabled = soundEnabled
        appStorageManager.hapticEnabled = hapticEnabled
        appStorageManager.ballSensitivity = ballSensitivity
        appStorageManager.preferredDifficulty = preferredDifficulty
        appStorageManager.playerName = playerName
    }
    
    func updateSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        appStorageManager.soundEnabled = enabled
    }
    
    func updateHapticEnabled(_ enabled: Bool) {
        hapticEnabled = enabled
        appStorageManager.hapticEnabled = enabled
        
        // Provide immediate haptic feedback if enabled
        if enabled {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func updateBallSensitivity(_ sensitivity: Double) {
        ballSensitivity = sensitivity
        appStorageManager.ballSensitivity = sensitivity
    }
    
    func updatePreferredDifficulty(_ difficulty: Difficulty) {
        preferredDifficulty = difficulty
        appStorageManager.preferredDifficulty = difficulty
    }
    
    func updatePlayerName(_ name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty && trimmedName.count <= 20 {
            playerName = trimmedName
            appStorageManager.playerName = trimmedName
            tempPlayerName = trimmedName
        }
    }
    
    func showNameChangeAlert() {
        tempPlayerName = playerName
        showingNameAlert = true
    }
    
    func confirmNameChange() {
        updatePlayerName(tempPlayerName)
        showingNameAlert = false
    }
    
    func cancelNameChange() {
        tempPlayerName = playerName
        showingNameAlert = false
    }
    
    func showResetAlert() {
        showingResetAlert = true
    }
    
    func resetGameData() {
        appStorageManager.resetGameStatistics()
        scoreStorage.clearAllScores()
        showingResetAlert = false
        
        // Provide haptic feedback
        if hapticEnabled {
            let notificationFeedback = UINotificationFeedbackGenerator()
            notificationFeedback.notificationOccurred(.success)
        }
    }
    
    func resetOnboarding() {
        appStorageManager.resetOnboarding()
        
        // Provide haptic feedback
        if hapticEnabled {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    func resetAllData() {
        appStorageManager.resetAllData()
        scoreStorage.clearAllScores()
        loadSettings() // Reload default settings
        showingResetAlert = false
        
        // Provide haptic feedback
        if hapticEnabled {
            let notificationFeedback = UINotificationFeedbackGenerator()
            notificationFeedback.notificationOccurred(.warning)
        }
    }
    
    // MARK: - Computed Properties
    
    var sensitivityText: String {
        switch ballSensitivity {
        case 0.0...0.5:
            return "Low"
        case 0.5...1.0:
            return "Normal"
        case 1.0...1.5:
            return "High"
        default:
            return "Very High"
        }
    }
    
    var difficultyDescription: String {
        switch preferredDifficulty {
        case .easy:
            return "Perfect for beginners"
        case .medium:
            return "Balanced challenge"
        case .hard:
            return "For experienced players"
        }
    }
    
    var playerStats: String {
        let highScore = appStorageManager.highScore
        let gamesPlayed = appStorageManager.totalGamesPlayed
        let averageScore = appStorageManager.averageScore
        
        if gamesPlayed == 0 {
            return "No games played yet"
        } else {
            return "High Score: \(highScore) • Games: \(gamesPlayed) • Avg: \(Int(averageScore))"
        }
    }
    
    var isPlayerNameValid: Bool {
        let trimmed = tempPlayerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= 20
    }
    
    // MARK: - App Info
    
    var appVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    var buildNumber: String {
        return Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    var appVersionText: String {
        return "Version \(appVersion) (\(buildNumber))"
    }
}
