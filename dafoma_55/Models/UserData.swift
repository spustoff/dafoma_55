//
//  UserData.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class UserData: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("currentOnboardingPage") var currentOnboardingPage: Int = 0
    @AppStorage("highScore") var highScore: Int = 0
    @AppStorage("totalGamesPlayed") var totalGamesPlayed: Int = 0
    @AppStorage("totalScore") var totalScore: Int = 0
    @AppStorage("preferredDifficulty") var preferredDifficultyRaw: String = Difficulty.easy.rawValue
    @AppStorage("soundEnabled") var soundEnabled: Bool = true
    @AppStorage("hapticEnabled") var hapticEnabled: Bool = true
    @AppStorage("ballSensitivity") var ballSensitivity: Double = 1.0
    @AppStorage("playerName") var playerName: String = "Player"
    
    var preferredDifficulty: Difficulty {
        get {
            Difficulty(rawValue: preferredDifficultyRaw) ?? .easy
        }
        set {
            preferredDifficultyRaw = newValue.rawValue
        }
    }
    
    func updateHighScore(_ newScore: Int) {
        if newScore > highScore {
            highScore = newScore
        }
    }
    
    func completeGame(score: Int) {
        totalGamesPlayed += 1
        totalScore += score
        updateHighScore(score)
    }
    
    func resetGameData() {
        highScore = 0
        totalGamesPlayed = 0
        totalScore = 0
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        currentOnboardingPage = 0
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        currentOnboardingPage = 0
    }
    
    func nextOnboardingPage() {
        currentOnboardingPage += 1
    }
    
    func previousOnboardingPage() {
        if currentOnboardingPage > 0 {
            currentOnboardingPage -= 1
        }
    }
    
    var averageScore: Double {
        guard totalGamesPlayed > 0 else { return 0 }
        return Double(totalScore) / Double(totalGamesPlayed)
    }
    
    var gamesPlayedText: String {
        return totalGamesPlayed == 1 ? "1 game played" : "\(totalGamesPlayed) games played"
    }
}
