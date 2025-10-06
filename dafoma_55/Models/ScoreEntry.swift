//
//  ScoreEntry.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

struct ScoreEntry: Identifiable, Codable, Comparable {
    let id = UUID()
    let playerName: String
    let score: Int
    let level: Int
    let difficulty: Difficulty
    let date: Date
    let gameTime: TimeInterval
    
    init(playerName: String, score: Int, level: Int, difficulty: Difficulty, gameTime: TimeInterval) {
        self.playerName = playerName
        self.score = score
        self.level = level
        self.difficulty = difficulty
        self.date = Date()
        self.gameTime = gameTime
    }
    
    static func < (lhs: ScoreEntry, rhs: ScoreEntry) -> Bool {
        return lhs.score < rhs.score
    }
    
    static func == (lhs: ScoreEntry, rhs: ScoreEntry) -> Bool {
        return lhs.id == rhs.id
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var formattedGameTime: String {
        let minutes = Int(gameTime) / 60
        let seconds = Int(gameTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var difficultyEmoji: String {
        switch difficulty {
        case .easy: return "🟢"
        case .medium: return "🟡"
        case .hard: return "🔴"
        }
    }
}
