//
//  GameState.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

enum GameStatus {
    case notStarted
    case playing
    case paused
    case gameOver
}

enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var ballSpeed: Double {
        switch self {
        case .easy: return 2.0
        case .medium: return 3.5
        case .hard: return 5.0
        }
    }
    
    var obstacleFrequency: Double {
        switch self {
        case .easy: return 3.0
        case .medium: return 2.0
        case .hard: return 1.5
        }
    }
}

struct Obstacle: Identifiable, Equatable {
    let id = UUID()
    var position: CGPoint
    var size: CGSize
    var color: Color
    var isCollected: Bool = false
    
    static func == (lhs: Obstacle, rhs: Obstacle) -> Bool {
        lhs.id == rhs.id
    }
}

struct Ball {
    var position: CGPoint
    var velocity: CGVector
    var radius: CGFloat
    var color: Color
    
    init(position: CGPoint = CGPoint(x: 200, y: 300), radius: CGFloat = 15) {
        self.position = position
        self.velocity = CGVector(dx: 0, dy: 0)
        self.radius = radius
        self.color = Color(hex: "#01ff00") // Green accent color
    }
}

class GameState: ObservableObject {
    @Published var status: GameStatus = .notStarted
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var lives: Int = 3
    @Published var ball: Ball = Ball()
    @Published var obstacles: [Obstacle] = []
    @Published var collectibles: [Obstacle] = []
    @Published var difficulty: Difficulty = .easy
    @Published var gameTime: TimeInterval = 0
    @Published var isGameActive: Bool = false
    
    // Game physics properties
    let gravity: CGFloat = 0.3
    let bounce: CGFloat = 0.7
    let friction: CGFloat = 0.995
    
    func startGame() {
        print("Starting game...")
        status = .playing
        isGameActive = true
        score = 0
        level = 1
        lives = 3
        gameTime = 0
        resetBall()
        generateObstacles()
        print("Game started - status: \(status), isGameActive: \(isGameActive)")
        print("Ball position: \(ball.position), obstacles: \(obstacles.count), collectibles: \(collectibles.count)")
    }
    
    func pauseGame() {
        status = .paused
        isGameActive = false
    }
    
    func resumeGame() {
        status = .playing
        isGameActive = true
    }
    
    func endGame() {
        status = .gameOver
        isGameActive = false
    }
    
    func resetBall() {
        ball = Ball(position: CGPoint(x: 200, y: 100))
        ball.velocity = CGVector(dx: 0, dy: 0)
    }
    
    func generateObstacles() {
        obstacles.removeAll()
        collectibles.removeAll()
        
        let obstacleCount = 5 + level
        let collectibleCount = 3 + (level / 2)
        
        // Generate obstacles
        for _ in 0..<obstacleCount {
            let obstacle = Obstacle(
                position: CGPoint(
                    x: Double.random(in: 50...350),
                    y: Double.random(in: 100...600)
                ),
                size: CGSize(width: 40, height: 40),
                color: Color(hex: "#f0048d") // Pink element color
            )
            obstacles.append(obstacle)
        }
        
        // Generate collectibles
        for _ in 0..<collectibleCount {
            let collectible = Obstacle(
                position: CGPoint(
                    x: Double.random(in: 50...350),
                    y: Double.random(in: 100...600)
                ),
                size: CGSize(width: 25, height: 25),
                color: Color(hex: "#fbaa1a") // Orange collectible color
            )
            collectibles.append(collectible)
        }
    }
    
    func updateBallPhysics(in bounds: CGRect) {
        guard isGameActive else { return }
        
        // Apply gravity
        ball.velocity.dy += gravity
        
        // Apply friction
        ball.velocity.dx *= friction
        ball.velocity.dy *= friction
        
        // Update position
        ball.position.x += ball.velocity.dx
        ball.position.y += ball.velocity.dy
        
        // Boundary collision detection
        if ball.position.x - ball.radius <= 0 || ball.position.x + ball.radius >= bounds.width {
            ball.velocity.dx *= -bounce
            ball.position.x = max(ball.radius, min(bounds.width - ball.radius, ball.position.x))
        }
        
        if ball.position.y - ball.radius <= 0 {
            ball.velocity.dy *= -bounce
            ball.position.y = ball.radius
        }
        
        // Bottom boundary - lose life
        if ball.position.y + ball.radius >= bounds.height {
            loseLife()
        }
    }
    
    func applyForce(_ force: CGVector) {
        ball.velocity.dx += force.dx
        ball.velocity.dy += force.dy
        print("Ball velocity after force: \(ball.velocity)")
    }
    
    func checkCollisions() {
        // Check obstacle collisions
        for (index, obstacle) in obstacles.enumerated() {
            if ballCollidesWithObstacle(obstacle) {
                // Remove obstacle and lose life
                obstacles.remove(at: index)
                loseLife()
                break
            }
        }
        
        // Check collectible collisions
        for (index, collectible) in collectibles.enumerated() {
            if ballCollidesWithObstacle(collectible) && !collectible.isCollected {
                // Collect item and add score
                collectibles[index].isCollected = true
                score += 10 * level
                collectibles.remove(at: index)
                break
            }
        }
        
        // Check level completion
        if collectibles.isEmpty {
            nextLevel()
        }
    }
    
    private func ballCollidesWithObstacle(_ obstacle: Obstacle) -> Bool {
        let distance = sqrt(
            pow(ball.position.x - obstacle.position.x, 2) +
            pow(ball.position.y - obstacle.position.y, 2)
        )
        return distance < ball.radius + min(obstacle.size.width, obstacle.size.height) / 2
    }
    
    func loseLife() {
        lives -= 1
        if lives <= 0 {
            endGame()
        } else {
            resetBall()
        }
    }
    
    func nextLevel() {
        level += 1
        score += 50 * level
        
        // Increase difficulty every 3 levels
        if level % 3 == 0 {
            switch difficulty {
            case .easy:
                difficulty = .medium
            case .medium:
                difficulty = .hard
            case .hard:
                break // Stay at hard
            }
        }
        
        generateObstacles()
        resetBall()
    }
}

// Color extension for hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
