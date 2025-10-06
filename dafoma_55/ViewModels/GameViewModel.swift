//
//  GameViewModel.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    static let shared = GameViewModel()
    
    @Published var gameState = GameState()
    @Published var userData = UserData()
    @Published var scoreStorage = ScoreStorage()
    
    private var gameTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private let appStorageManager = AppStorageManager.shared
    
    private init() {
        setupBindings()
    }
    
    private func setupBindings() {
        // Sync game state with user preferences
        gameState.difficulty = userData.preferredDifficulty
    }
    
    func startNewGame() {
        gameState.startGame()
        gameState.difficulty = userData.preferredDifficulty
        startGameLoop()
    }
    
    func pauseGame() {
        gameState.pauseGame()
        stopGameLoop()
    }
    
    func resumeGame() {
        gameState.resumeGame()
        startGameLoop()
    }
    
    func endGame() {
        gameState.endGame()
        stopGameLoop()
        
        // Save score and update statistics
        let scoreEntry = ScoreEntry(
            playerName: userData.playerName,
            score: gameState.score,
            level: gameState.level,
            difficulty: gameState.difficulty,
            gameTime: gameState.gameTime
        )
        
        scoreStorage.saveScore(scoreEntry)
        userData.completeGame(score: gameState.score)
        appStorageManager.updateGameStatistics(score: gameState.score)
    }
    
    func restartGame() {
        endGame()
        startNewGame()
    }
    
    private func startGameLoop() {
        stopGameLoop() // Stop any existing timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
    }
    
    private func stopGameLoop() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    private func updateGame() {
        guard gameState.isGameActive else { return }
        
        // Update game time
        gameState.gameTime += 1.0/60.0
        
        let bounds = CGRect(x: 0, y: 0, width: 400, height: 700) // Game area bounds
        gameState.updateBallPhysics(in: bounds)
        gameState.checkCollisions()
    }
    
    func handleTouchInput(at location: CGPoint, in bounds: CGRect) {
        guard gameState.isGameActive else { 
            print("Game not active, status: \(gameState.status)")
            return 
        }
        
        print("Touch input at: \(location), ball at: \(gameState.ball.position)")
        
        // Calculate force based on touch position relative to ball
        let dx = location.x - gameState.ball.position.x
        let dy = location.y - gameState.ball.position.y
        
        // Apply a stronger upward force for better responsiveness
        let force = CGVector(
            dx: dx * 0.1 * userData.ballSensitivity,
            dy: (dy - 50) * 0.1 * userData.ballSensitivity // Add upward bias
        )
        
        gameState.applyForce(force)
        print("Applied force: \(force)")
        
        // Haptic feedback if enabled
        if userData.hapticEnabled {
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    func handleDragGesture(_ value: DragGesture.Value) {
        guard gameState.isGameActive else { return }
        
        let translation = value.translation
        let velocity = CGVector(
            dx: translation.width * 0.01 * userData.ballSensitivity,
            dy: translation.height * 0.01 * userData.ballSensitivity
        )
        
        gameState.applyForce(velocity)
    }
    
    // MARK: - Game State Queries
    
    var isGameInProgress: Bool {
        return gameState.status == .playing
    }
    
    var isGamePaused: Bool {
        return gameState.status == .paused
    }
    
    var isGameOver: Bool {
        return gameState.status == .gameOver
    }
    
    var canResumeGame: Bool {
        return gameState.status == .paused
    }
    
    var formattedGameTime: String {
        let minutes = Int(gameState.gameTime) / 60
        let seconds = Int(gameState.gameTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var formattedScore: String {
        return NumberFormatter.localizedString(from: NSNumber(value: gameState.score), number: .decimal)
    }
    
    var currentRank: Int {
        return scoreStorage.getRank(for: gameState.score)
    }
    
    var isNewHighScore: Bool {
        return gameState.score > userData.highScore
    }
    
    // MARK: - Settings Integration
    
    func updateDifficulty(_ difficulty: Difficulty) {
        gameState.difficulty = difficulty
        userData.preferredDifficulty = difficulty
        appStorageManager.preferredDifficulty = difficulty
    }
    
    func updateBallSensitivity(_ sensitivity: Double) {
        userData.ballSensitivity = sensitivity
        appStorageManager.ballSensitivity = sensitivity
    }
    
    func onViewAppear() {
        // Resume game if it was paused due to view disappearing
        if gameState.status == .paused && gameState.isGameActive {
            resumeGame()
        } else if gameState.status == .notStarted {
            // Start new game only if no game is in progress
            startNewGame()
        }
    }
    
    func onViewDisappear() {
        // Pause game when view disappears but don't stop it completely
        if gameState.status == .playing {
            pauseGame()
        }
    }
    
    deinit {
        stopGameLoop()
    }
}
