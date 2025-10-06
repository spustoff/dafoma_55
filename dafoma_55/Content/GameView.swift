//
//  GameView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct GameView: View {
    @ObservedObject private var viewModel = GameViewModel.shared
    @State private var showingPauseMenu = false
    @State private var showingGameOverScreen = false
    
    var body: some View {
        ZStack {
            // Background gradient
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
            
            VStack(spacing: 0) {
                // Top HUD
                gameHUD
                
                // Game Area
                gameArea
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Bottom Controls
                gameControls
            }
        }
        .onAppear {
            viewModel.onViewAppear()
        }
        .onDisappear {
            viewModel.onViewDisappear()
        }
        .sheet(isPresented: $showingPauseMenu) {
            PauseMenuView(viewModel: viewModel, isPresented: $showingPauseMenu)
        }
        .sheet(isPresented: $showingGameOverScreen) {
            GameOverView(viewModel: viewModel, isPresented: $showingGameOverScreen)
        }
        .onChange(of: viewModel.isGameOver) { isGameOver in
            if isGameOver {
                showingGameOverScreen = true
            }
        }
    }
    
    private var gameHUD: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Score: \(viewModel.formattedScore)")
                    .font(.headline)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                Text("Level: \(viewModel.gameState.level)")
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#fbaa1a"))
            }
            
            Spacer()
            
            // Game status indicator
            VStack(spacing: 2) {
                Circle()
                    .fill(viewModel.gameState.isGameActive ? Color(hex: "#01ff00") : Color(hex: "#f0048d"))
                    .frame(width: 8, height: 8)
                
                Text(gameStatusText)
                    .font(.caption2)
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Lives: \(viewModel.gameState.lives)")
                    .font(.headline)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                Text(viewModel.formattedGameTime)
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#fbaa1a"))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var gameStatusText: String {
        switch viewModel.gameState.status {
        case .notStarted: return "Ready"
        case .playing: return "Playing"
        case .paused: return "Paused"
        case .gameOver: return "Game Over"
        }
    }
    
    private var gameArea: some View {
        GeometryReader { geometry in
            ZStack {
                // Game boundaries
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color(hex: "#f7f7f7").opacity(0.3), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.black.opacity(0.1))
                    )
                
                // Obstacles
                ForEach(viewModel.gameState.obstacles) { obstacle in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(obstacle.color)
                        .frame(width: obstacle.size.width, height: obstacle.size.height)
                        .position(obstacle.position)
                        .shadow(color: obstacle.color.opacity(0.5), radius: 5)
                }
                
                // Collectibles
                ForEach(viewModel.gameState.collectibles) { collectible in
                    Circle()
                        .fill(collectible.color)
                        .frame(width: collectible.size.width, height: collectible.size.height)
                        .position(collectible.position)
                        .shadow(color: collectible.color.opacity(0.7), radius: 8)
                        .scaleEffect(collectible.isCollected ? 0 : 1)
                        .animation(.easeInOut(duration: 0.3), value: collectible.isCollected)
                }
                
                // Ball
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                viewModel.gameState.ball.color,
                                viewModel.gameState.ball.color.opacity(0.7)
                            ],
                            center: .topLeading,
                            startRadius: 5,
                            endRadius: 15
                        )
                    )
                    .frame(width: viewModel.gameState.ball.radius * 2, height: viewModel.gameState.ball.radius * 2)
                    .position(viewModel.gameState.ball.position)
                    .shadow(color: viewModel.gameState.ball.color.opacity(0.8), radius: 10)
                    .scaleEffect(viewModel.isGameInProgress ? 1.0 : 0.8)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.isGameInProgress)
            }
            .simultaneousGesture(
                TapGesture()
                    .onEnded { _ in
                        // Apply upward force when tapped
                        let bounds = geometry.frame(in: .local)
                        let tapPoint = CGPoint(x: bounds.midX, y: bounds.midY - 100)
                        viewModel.handleTouchInput(at: tapPoint, in: bounds)
                    }
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        viewModel.handleDragGesture(value)
                    }
            )
        }
        .padding(.horizontal, 20)
    }
    
    private var gameControls: some View {
        HStack(spacing: 30) {
            // Pause Button
            Button(action: {
                if viewModel.isGameInProgress {
                    viewModel.pauseGame()
                    showingPauseMenu = true
                }
            }) {
                Image(systemName: "pause.fill")
                    .font(.title2)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(Color(hex: "#fbaa1a"))
                            .shadow(radius: 5)
                    )
            }
            .disabled(!viewModel.isGameInProgress)
            .opacity(viewModel.isGameInProgress ? 1.0 : 0.5)
            
            Spacer()
            
            // Difficulty Indicator
            VStack(spacing: 4) {
                Text(viewModel.gameState.difficulty.rawValue)
                    .font(.caption)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                HStack(spacing: 2) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(index < difficultyLevel ? Color(hex: "#f0048d") : Color(hex: "#f7f7f7").opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
            }
            
            Spacer()
            
            // Restart Button
            Button(action: {
                viewModel.restartGame()
            }) {
                Image(systemName: "arrow.clockwise")
                    .font(.title2)
                    .foregroundColor(Color(hex: "#f7f7f7"))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(Color(hex: "#f0048d"))
                            .shadow(radius: 5)
                    )
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
    }
    
    private var difficultyLevel: Int {
        switch viewModel.gameState.difficulty {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        }
    }
}

// MARK: - Pause Menu View
struct PauseMenuView: View {
    @ObservedObject var viewModel: GameViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Game Paused")
                    .font(.largeTitle)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                VStack(spacing: 20) {
                    MenuButton(
                        title: "Resume",
                        icon: "play.fill",
                        color: Color(hex: "#01ff00")
                    ) {
                        viewModel.resumeGame()
                        isPresented = false
                    }
                    
                    MenuButton(
                        title: "Restart",
                        icon: "arrow.clockwise",
                        color: Color(hex: "#fbaa1a")
                    ) {
                        viewModel.restartGame()
                        isPresented = false
                    }
                    
                    MenuButton(
                        title: "End Game",
                        icon: "stop.fill",
                        color: Color(hex: "#f0048d")
                    ) {
                        viewModel.endGame()
                        isPresented = false
                    }
                }
            }
            .padding(40)
        }
    }
}

// MARK: - Game Over View
struct GameOverView: View {
    @ObservedObject var viewModel: GameViewModel
    @Binding var isPresented: Bool
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "#2490ad"),
                    Color(hex: "#3c166d")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Game Over")
                    .font(.largeTitle)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                if viewModel.isNewHighScore {
                    Text("🎉 New High Score! 🎉")
                        .font(.title2)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color(hex: "#fbaa1a"))
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 15) {
                    ScoreRow(label: "Final Score", value: viewModel.formattedScore)
                    ScoreRow(label: "Level Reached", value: "\(viewModel.gameState.level)")
                    ScoreRow(label: "Time Played", value: viewModel.formattedGameTime)
                    ScoreRow(label: "Difficulty", value: viewModel.gameState.difficulty.rawValue)
                    ScoreRow(label: "Rank", value: "#\(viewModel.currentRank)")
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.black.opacity(0.3))
                )
                
                VStack(spacing: 15) {
                    MenuButton(
                        title: "Play Again",
                        icon: "play.fill",
                        color: Color(hex: "#01ff00")
                    ) {
                        viewModel.restartGame()
                        isPresented = false
                    }
                    
                    MenuButton(
                        title: "Main Menu",
                        icon: "house.fill",
                        color: Color(hex: "#fbaa1a")
                    ) {
                        isPresented = false
                        dismiss()
                    }
                }
            }
            .padding(40)
        }
    }
}

// MARK: - Helper Views
struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title3)
                
                Text(title)
                    .font(.headline)
                    .font(.system(size: 17, weight: .semibold))
                
                Spacer()
            }
            .foregroundColor(Color(hex: "#f7f7f7"))
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .shadow(radius: 5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ScoreRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color(hex: "#fbaa1a"))
        }
        .font(.subheadline)
    }
}

#Preview {
    GameView()
}
