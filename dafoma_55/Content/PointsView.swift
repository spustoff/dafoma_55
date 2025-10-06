//
//  PointsView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct PointsView: View {
    @StateObject private var scoreStorage = ScoreStorage()
    @StateObject private var userData = UserData()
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
                        // Personal Stats Header
                        personalStatsSection
                        
                        // Achievement Cards
                        achievementsSection
                        
                        // Recent Scores
                        recentScoresSection
                        
                        // Statistics Breakdown
                        statisticsSection
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Your Points")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#fbaa1a"))
                    .font(.system(size: 17, weight: .semibold))
                }
            }
        }
    }
    
    private var personalStatsSection: some View {
        VStack(spacing: 20) {
            // Player Name and Avatar
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#fbaa1a"), Color(hex: "#f0048d")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Text(String(userData.playerName.prefix(1)).uppercased())
                        .font(.largeTitle)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "#f7f7f7"))
                }
                
                Text(userData.playerName)
                    .font(.title2)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
            }
            
            // Main Stats Grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 15) {
                StatCard(
                    title: "High Score",
                    value: "\(userData.highScore)",
                    icon: "crown.fill",
                    color: Color(hex: "#fbaa1a")
                )
                
                StatCard(
                    title: "Games Played",
                    value: "\(userData.totalGamesPlayed)",
                    icon: "gamecontroller.fill",
                    color: Color(hex: "#f0048d")
                )
                
                StatCard(
                    title: "Total Points",
                    value: "\(userData.totalScore)",
                    icon: "star.fill",
                    color: Color(hex: "#01ff00")
                )
                
                StatCard(
                    title: "Average Score",
                    value: "\(Int(userData.averageScore))",
                    icon: "chart.line.uptrend.xyaxis",
                    color: Color(hex: "#f7f7f7")
                )
            }
        }
    }
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Achievements")
                .font(.headline)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#fbaa1a"))
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(achievements, id: \.title) { achievement in
                    AchievementCard(achievement: achievement)
                }
            }
        }
    }
    
    private var recentScoresSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Recent Games")
                    .font(.headline)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "#fbaa1a"))
                
                Spacer()
                
                if scoreStorage.hasScores {
                    NavigationLink("View All") {
                        ScoreboardView()
                    }
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#f0048d"))
                }
            }
            
            if scoreStorage.hasScores {
                LazyVStack(spacing: 10) {
                    ForEach(Array(scoreStorage.getTopScores(limit: 3).enumerated()), id: \.element.id) { index, score in
                        RecentScoreRow(score: score, rank: index + 1)
                    }
                }
            } else {
                EmptyRecentScores()
            }
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Statistics Breakdown")
                .font(.headline)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#fbaa1a"))
            
            VStack(spacing: 12) {
                StatisticRow(
                    label: "Best Difficulty",
                    value: bestDifficulty,
                    icon: "gauge"
                )
                
                StatisticRow(
                    label: "Favorite Difficulty",
                    value: userData.preferredDifficulty.rawValue,
                    icon: "heart.fill"
                )
                
                StatisticRow(
                    label: "Current Rank",
                    value: currentRank,
                    icon: "number"
                )
                
                if let personalBest = scoreStorage.getPersonalBest(playerName: userData.playerName) {
                    StatisticRow(
                        label: "Personal Best Date",
                        value: personalBest.formattedDate,
                        icon: "calendar"
                    )
                }
            }
            .padding(15)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.3))
            )
        }
    }
    
    // MARK: - Computed Properties
    
    private var achievements: [Achievement] {
        [
            Achievement(
                title: "First Steps",
                description: "Play your first game",
                icon: "play.fill",
                isUnlocked: userData.totalGamesPlayed >= 1,
                color: Color(hex: "#01ff00")
            ),
            Achievement(
                title: "Score Hunter",
                description: "Score 1000 points",
                icon: "target",
                isUnlocked: userData.highScore >= 1000,
                color: Color(hex: "#fbaa1a")
            ),
            Achievement(
                title: "Dedicated Player",
                description: "Play 10 games",
                icon: "gamecontroller.fill",
                isUnlocked: userData.totalGamesPlayed >= 10,
                color: Color(hex: "#f0048d")
            ),
            Achievement(
                title: "High Scorer",
                description: "Score 5000 points",
                icon: "crown.fill",
                isUnlocked: userData.highScore >= 5000,
                color: Color(hex: "#fbaa1a")
            )
        ]
    }
    
    private var bestDifficulty: String {
        let scores = scoreStorage.scores.filter { $0.playerName == userData.playerName }
        guard !scores.isEmpty else { return "None" }
        
        let difficultyScores = Dictionary(grouping: scores, by: { $0.difficulty })
        let averages = difficultyScores.mapValues { scores in
            scores.map { $0.score }.reduce(0, +) / scores.count
        }
        
        let best = averages.max { $0.value < $1.value }
        return best?.key.rawValue ?? "None"
    }
    
    private var currentRank: String {
        guard userData.highScore > 0 else { return "Unranked" }
        let rank = scoreStorage.getRank(for: userData.highScore)
        return "#\(rank)"
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Color(hex: "#f7f7f7"))
            
            Text(title)
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct Achievement {
    let title: String
    let description: String
    let icon: String
    let isUnlocked: Bool
    let color: Color
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(achievement.isUnlocked ? achievement.color : Color(hex: "#f7f7f7").opacity(0.3))
            
            Text(achievement.title)
                .font(.subheadline)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(achievement.isUnlocked ? Color(hex: "#f7f7f7") : Color(hex: "#f7f7f7").opacity(0.5))
                .multilineTextAlignment(.center)
            
            Text(achievement.description)
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            achievement.isUnlocked ? achievement.color.opacity(0.5) : Color.clear,
                            lineWidth: 1
                        )
                )
        )
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
}

struct RecentScoreRow: View {
    let score: ScoreEntry
    let rank: Int
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank
            Text("\(rank)")
                .font(.headline)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(Color(hex: "#fbaa1a"))
                .frame(width: 25)
            
            // Score Info
            VStack(alignment: .leading, spacing: 2) {
                Text("\(score.score) points")
                    .font(.subheadline)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                HStack(spacing: 8) {
                    Text(score.difficultyEmoji)
                    Text("Level \(score.level)")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                }
            }
            
            Spacer()
            
            Text(score.formattedDate)
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.6))
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.black.opacity(0.2))
        )
    }
}

struct EmptyRecentScores: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 40))
                .foregroundColor(Color(hex: "#fbaa1a").opacity(0.5))
            
            Text("No games played yet")
                .font(.subheadline)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
            
            Text("Start playing to see your scores here!")
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.2))
        )
    }
}

struct StatisticRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: "#fbaa1a"))
                .frame(width: 20)
            
            Text(label)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#f7f7f7"))
        }
        .font(.subheadline)
    }
}

#Preview {
    PointsView()
}
