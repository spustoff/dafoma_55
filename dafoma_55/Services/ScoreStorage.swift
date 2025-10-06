//
//  ScoreStorage.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

class ScoreStorage: ObservableObject {
    @Published var scores: [ScoreEntry] = []
    private let userDefaults = UserDefaults.standard
    private let scoresKey = "SavedScores"
    private let maxScores = 50 // Keep only top 50 scores
    
    init() {
        loadScores()
    }
    
    func saveScore(_ entry: ScoreEntry) {
        scores.append(entry)
        scores.sort { $0.score > $1.score } // Sort by highest score first
        
        // Keep only the top scores
        if scores.count > maxScores {
            scores = Array(scores.prefix(maxScores))
        }
        
        saveScores()
    }
    
    func getTopScores(limit: Int = 10) -> [ScoreEntry] {
        return Array(scores.prefix(limit))
    }
    
    func getScoresForDifficulty(_ difficulty: Difficulty, limit: Int = 10) -> [ScoreEntry] {
        return scores
            .filter { $0.difficulty == difficulty }
            .prefix(limit)
            .map { $0 }
    }
    
    func getPersonalBest(playerName: String) -> ScoreEntry? {
        return scores
            .filter { $0.playerName == playerName }
            .first // Already sorted by highest score
    }
    
    func clearAllScores() {
        scores.removeAll()
        saveScores()
    }
    
    private func saveScores() {
        do {
            let data = try JSONEncoder().encode(scores)
            userDefaults.set(data, forKey: scoresKey)
        } catch {
            print("Failed to save scores: \(error)")
        }
    }
    
    private func loadScores() {
        guard let data = userDefaults.data(forKey: scoresKey) else {
            // No saved scores, start with empty array
            scores = []
            return
        }
        
        do {
            scores = try JSONDecoder().decode([ScoreEntry].self, from: data)
            scores.sort { $0.score > $1.score } // Ensure sorted order
        } catch {
            print("Failed to load scores: \(error)")
            scores = []
        }
    }
    
    var hasScores: Bool {
        return !scores.isEmpty
    }
    
    var totalScoresCount: Int {
        return scores.count
    }
    
    func getRank(for score: Int) -> Int {
        let betterScores = scores.filter { $0.score > score }
        return betterScores.count + 1
    }
}
