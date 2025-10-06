//
//  ScoreboardView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct ScoreboardView: View {
    @StateObject private var scoreStorage = ScoreStorage()
    @State private var selectedDifficulty: Difficulty? = nil
    @State private var showingAllScores = false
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
                
                if scoreStorage.hasScores {
                    ScrollView {
                        VStack(spacing: 25) {
                            // Filter Section
                            filterSection
                            
                            // Scores List
                            scoresSection
                            
                            Spacer(minLength: 50)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Scoreboard")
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
    
    private var filterSection: some View {
        VStack(spacing: 15) {
            Text("Filter by Difficulty")
                .font(.headline)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#fbaa1a"))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // All Scores Filter
                    FilterChip(
                        title: "All",
                        isSelected: selectedDifficulty == nil
                    ) {
                        selectedDifficulty = nil
                    }
                    
                    // Difficulty Filters
                    ForEach(Difficulty.allCases, id: \.self) { difficulty in
                        FilterChip(
                            title: difficulty.rawValue,
                            emoji: difficultyEmoji(for: difficulty),
                            isSelected: selectedDifficulty == difficulty
                        ) {
                            selectedDifficulty = difficulty
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    private var scoresSection: some View {
        VStack(spacing: 15) {
            HStack {
                Text("High Scores")
                    .font(.headline)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "#fbaa1a"))
                
                Spacer()
                
                Text("\(filteredScores.count) scores")
                    .font(.caption)
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
            }
            
            LazyVStack(spacing: 12) {
                ForEach(Array(filteredScores.enumerated()), id: \.element.id) { index, score in
                    ScoreCard(
                        score: score,
                        rank: index + 1,
                        isTopScore: index < 3
                    )
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 30) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 80))
                .foregroundColor(Color(hex: "#fbaa1a").opacity(0.5))
            
            VStack(spacing: 15) {
                Text("No Scores Yet")
                    .font(.title2)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                Text("Play your first game to see your scores here!")
                    .font(.body)
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            
            Button("Start Playing") {
                dismiss()
            }
            .font(.headline)
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(Color(hex: "#f7f7f7"))
            .padding(.horizontal, 30)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(hex: "#fbaa1a"))
                    .shadow(color: Color(hex: "#fbaa1a").opacity(0.5), radius: 10)
            )
        }
        .padding(40)
    }
    
    private var filteredScores: [ScoreEntry] {
        if let difficulty = selectedDifficulty {
            return scoreStorage.getScoresForDifficulty(difficulty, limit: 50)
        } else {
            return Array(scoreStorage.scores.prefix(50))
        }
    }
    
    private func difficultyEmoji(for difficulty: Difficulty) -> String {
        switch difficulty {
        case .easy: return "🟢"
        case .medium: return "🟡"
        case .hard: return "🔴"
        }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let emoji: String?
    let isSelected: Bool
    let action: () -> Void
    
    init(title: String, emoji: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.emoji = emoji
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let emoji = emoji {
                    Text(emoji)
                        .font(.caption)
                }
                
                Text(title)
                    .font(.subheadline)
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundColor(isSelected ? Color(hex: "#f7f7f7") : Color(hex: "#f7f7f7").opacity(0.7))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color(hex: "#fbaa1a") : Color.black.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color(hex: "#f7f7f7").opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Score Card
struct ScoreCard: View {
    let score: ScoreEntry
    let rank: Int
    let isTopScore: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 40, height: 40)
                
                if rank <= 3 {
                    Image(systemName: rankIcon)
                        .font(.title3)
                        .foregroundColor(Color(hex: "#f7f7f7"))
                } else {
                    Text("\(rank)")
                        .font(.headline)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "#f7f7f7"))
                }
            }
            
            // Score Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(score.playerName)
                        .font(.headline)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "#f7f7f7"))
                    
                    Spacer()
                    
                    Text("\(score.score)")
                        .font(.title3)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "#fbaa1a"))
                }
                
                HStack(spacing: 15) {
                    HStack(spacing: 4) {
                        Text(score.difficultyEmoji)
                        Text(score.difficulty.rawValue)
                            .font(.caption)
                            .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    }
                    
                    Text("Level \(score.level)")
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    
                    Text(score.formattedGameTime)
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    
                    Spacer()
                    
                    Text(score.formattedDate)
                        .font(.caption)
                        .foregroundColor(Color(hex: "#f7f7f7").opacity(0.6))
                }
            }
        }
        .padding(15)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(isTopScore ? Color(hex: "#fbaa1a").opacity(0.5) : Color.clear, lineWidth: 1)
                )
        )
    }
    
    private var rankColor: Color {
        switch rank {
        case 1:
            return Color(hex: "#fbaa1a") // Gold
        case 2:
            return Color(hex: "#f7f7f7") // Silver
        case 3:
            return Color(hex: "#f0048d") // Bronze/Pink
        default:
            return Color.black.opacity(0.5)
        }
    }
    
    private var rankIcon: String {
        switch rank {
        case 1:
            return "crown.fill"
        case 2:
            return "medal.fill"
        case 3:
            return "star.fill"
        default:
            return ""
        }
    }
}

#Preview {
    ScoreboardView()
}
