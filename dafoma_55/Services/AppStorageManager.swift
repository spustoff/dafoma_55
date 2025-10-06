//
//  AppStorageManager.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class AppStorageManager: ObservableObject {
    static let shared = AppStorageManager()
    
    private init() {}
    
    // Game Settings Keys
    private enum Keys {
        static let soundEnabled = "soundEnabled"
        static let hapticEnabled = "hapticEnabled"
        static let ballSensitivity = "ballSensitivity"
        static let preferredDifficulty = "preferredDifficulty"
        static let playerName = "playerName"
        
        // Onboarding Keys
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let currentOnboardingPage = "currentOnboardingPage"
        
        // Statistics Keys
        static let highScore = "highScore"
        static let totalGamesPlayed = "totalGamesPlayed"
        static let totalScore = "totalScore"
        static let firstLaunchDate = "firstLaunchDate"
        static let lastPlayDate = "lastPlayDate"
        
        // App Settings
        static let appVersion = "appVersion"
        static let tutorialShown = "tutorialShown"
    }
    
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Game Settings
    
    var soundEnabled: Bool {
        get { userDefaults.bool(forKey: Keys.soundEnabled) }
        set { 
            userDefaults.set(newValue, forKey: Keys.soundEnabled)
            objectWillChange.send()
        }
    }
    
    var hapticEnabled: Bool {
        get { userDefaults.bool(forKey: Keys.hapticEnabled) }
        set { 
            userDefaults.set(newValue, forKey: Keys.hapticEnabled)
            objectWillChange.send()
        }
    }
    
    var ballSensitivity: Double {
        get { 
            let value = userDefaults.double(forKey: Keys.ballSensitivity)
            return value == 0 ? 1.0 : value // Default to 1.0 if not set
        }
        set { 
            userDefaults.set(newValue, forKey: Keys.ballSensitivity)
            objectWillChange.send()
        }
    }
    
    var preferredDifficulty: Difficulty {
        get {
            let rawValue = userDefaults.string(forKey: Keys.preferredDifficulty) ?? Difficulty.easy.rawValue
            return Difficulty(rawValue: rawValue) ?? .easy
        }
        set {
            userDefaults.set(newValue.rawValue, forKey: Keys.preferredDifficulty)
            objectWillChange.send()
        }
    }
    
    var playerName: String {
        get { userDefaults.string(forKey: Keys.playerName) ?? "Player" }
        set { 
            userDefaults.set(newValue, forKey: Keys.playerName)
            objectWillChange.send()
        }
    }
    
    // MARK: - Onboarding
    
    var hasCompletedOnboarding: Bool {
        get { userDefaults.bool(forKey: Keys.hasCompletedOnboarding) }
        set { 
            userDefaults.set(newValue, forKey: Keys.hasCompletedOnboarding)
            objectWillChange.send()
        }
    }
    
    var currentOnboardingPage: Int {
        get { userDefaults.integer(forKey: Keys.currentOnboardingPage) }
        set { 
            userDefaults.set(newValue, forKey: Keys.currentOnboardingPage)
            objectWillChange.send()
        }
    }
    
    // MARK: - Statistics
    
    var highScore: Int {
        get { userDefaults.integer(forKey: Keys.highScore) }
        set { 
            userDefaults.set(newValue, forKey: Keys.highScore)
            objectWillChange.send()
        }
    }
    
    var totalGamesPlayed: Int {
        get { userDefaults.integer(forKey: Keys.totalGamesPlayed) }
        set { 
            userDefaults.set(newValue, forKey: Keys.totalGamesPlayed)
            objectWillChange.send()
        }
    }
    
    var totalScore: Int {
        get { userDefaults.integer(forKey: Keys.totalScore) }
        set { 
            userDefaults.set(newValue, forKey: Keys.totalScore)
            objectWillChange.send()
        }
    }
    
    var firstLaunchDate: Date? {
        get { userDefaults.object(forKey: Keys.firstLaunchDate) as? Date }
        set { 
            userDefaults.set(newValue, forKey: Keys.firstLaunchDate)
            objectWillChange.send()
        }
    }
    
    var lastPlayDate: Date? {
        get { userDefaults.object(forKey: Keys.lastPlayDate) as? Date }
        set { 
            userDefaults.set(newValue, forKey: Keys.lastPlayDate)
            objectWillChange.send()
        }
    }
    
    // MARK: - App Settings
    
    var appVersion: String? {
        get { userDefaults.string(forKey: Keys.appVersion) }
        set { 
            userDefaults.set(newValue, forKey: Keys.appVersion)
            objectWillChange.send()
        }
    }
    
    var tutorialShown: Bool {
        get { userDefaults.bool(forKey: Keys.tutorialShown) }
        set { 
            userDefaults.set(newValue, forKey: Keys.tutorialShown)
            objectWillChange.send()
        }
    }
    
    // MARK: - Utility Methods
    
    func initializeDefaultValues() {
        if firstLaunchDate == nil {
            firstLaunchDate = Date()
        }
        
        // Set default values if not already set
        if userDefaults.object(forKey: Keys.soundEnabled) == nil {
            soundEnabled = true
        }
        
        if userDefaults.object(forKey: Keys.hapticEnabled) == nil {
            hapticEnabled = true
        }
        
        if userDefaults.object(forKey: Keys.ballSensitivity) == nil {
            ballSensitivity = 1.0
        }
        
        if userDefaults.object(forKey: Keys.preferredDifficulty) == nil {
            preferredDifficulty = .easy
        }
        
        if userDefaults.object(forKey: Keys.playerName) == nil {
            playerName = "Player"
        }
    }
    
    func updateGameStatistics(score: Int) {
        totalGamesPlayed += 1
        totalScore += score
        lastPlayDate = Date()
        
        if score > highScore {
            highScore = score
        }
    }
    
    func resetGameStatistics() {
        highScore = 0
        totalGamesPlayed = 0
        totalScore = 0
        lastPlayDate = nil
    }
    
    func resetOnboarding() {
        hasCompletedOnboarding = false
        currentOnboardingPage = 0
    }
    
    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier!
        userDefaults.removePersistentDomain(forName: domain)
        userDefaults.synchronize()
        
        // Reinitialize default values
        initializeDefaultValues()
        objectWillChange.send()
    }
    
    var averageScore: Double {
        guard totalGamesPlayed > 0 else { return 0 }
        return Double(totalScore) / Double(totalGamesPlayed)
    }
    
    var daysSinceFirstLaunch: Int {
        guard let firstLaunch = firstLaunchDate else { return 0 }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: firstLaunch, to: Date())
        return components.day ?? 0
    }
}
