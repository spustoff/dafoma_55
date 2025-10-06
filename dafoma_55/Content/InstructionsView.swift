//
//  InstructionsView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct InstructionsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0
    
    private let instructionTabs = [
        InstructionTab(
            title: "Basic Controls",
            icon: "hand.tap.fill",
            content: [
                InstructionItem(
                    icon: "hand.tap",
                    title: "Tap to Move",
                    description: "Tap anywhere on the screen to apply force to your ball. The further you tap from the ball, the stronger the force will be."
                ),
                InstructionItem(
                    icon: "hand.draw",
                    title: "Drag for Precision",
                    description: "Drag your finger to apply continuous force. This gives you more precise control over the ball's movement."
                ),
                InstructionItem(
                    icon: "arrow.up.and.down.and.arrow.left.and.right",
                    title: "Physics-Based",
                    description: "The ball follows realistic physics with gravity, bounce, and friction. Master these to become a pro!"
                )
            ]
        ),
        InstructionTab(
            title: "Game Elements",
            icon: "gamecontroller.fill",
            content: [
                InstructionItem(
                    icon: "circle.fill",
                    title: "Collectibles",
                    description: "Collect orange gems to earn points. Each gem gives you 10 points multiplied by your current level.",
                    color: Color(hex: "#fbaa1a")
                ),
                InstructionItem(
                    icon: "square.fill",
                    title: "Obstacles",
                    description: "Avoid pink obstacles! Hitting them will cost you a life and remove the obstacle from the field.",
                    color: Color(hex: "#f0048d")
                ),
                InstructionItem(
                    icon: "heart.fill",
                    title: "Lives",
                    description: "You start with 3 lives. Lose all lives and it's game over! Falling off the bottom also costs a life.",
                    color: Color(hex: "#01ff00")
                )
            ]
        ),
        InstructionTab(
            title: "Scoring & Levels",
            icon: "trophy.fill",
            content: [
                InstructionItem(
                    icon: "star.fill",
                    title: "Level Progression",
                    description: "Complete a level by collecting all gems. Each new level adds more obstacles and collectibles."
                ),
                InstructionItem(
                    icon: "gauge",
                    title: "Difficulty Scaling",
                    description: "Every 3 levels, the difficulty increases. Higher difficulty means faster ball speed and more frequent obstacles."
                ),
                InstructionItem(
                    icon: "number",
                    title: "Bonus Points",
                    description: "Earn 50 bonus points for completing each level. The faster you complete it, the better!"
                )
            ]
        ),
        InstructionTab(
            title: "Tips & Tricks",
            icon: "lightbulb.fill",
            content: [
                InstructionItem(
                    icon: "target",
                    title: "Plan Your Moves",
                    description: "Look ahead and plan your path. Sometimes it's better to take a longer route to avoid obstacles."
                ),
                InstructionItem(
                    icon: "speedometer",
                    title: "Control Your Speed",
                    description: "You don't always need maximum force. Gentle taps can give you better control in tight spaces."
                ),
                InstructionItem(
                    icon: "arrow.triangle.2.circlepath",
                    title: "Use the Walls",
                    description: "Bounce off walls strategically to reach difficult collectibles or avoid obstacles."
                ),
                InstructionItem(
                    icon: "gear",
                    title: "Adjust Settings",
                    description: "Customize ball sensitivity in settings to match your play style. Lower sensitivity for precision, higher for quick movements."
                )
            ]
        )
    ]
    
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
                
                VStack(spacing: 0) {
                    // Tab Selector
                    tabSelector
                    
                    // Content
                    TabView(selection: $selectedTab) {
                        ForEach(Array(instructionTabs.enumerated()), id: \.offset) { index, tab in
                            InstructionTabView(tab: tab)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                }
            }
            .navigationTitle("How to Play")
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
    
    private var tabSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(Array(instructionTabs.enumerated()), id: \.offset) { index, tab in
                    TabSelectorButton(
                        title: tab.title,
                        icon: tab.icon,
                        isSelected: selectedTab == index
                    ) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedTab = index
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 15)
    }
}

// MARK: - Data Models
struct InstructionTab {
    let title: String
    let icon: String
    let content: [InstructionItem]
}

struct InstructionItem {
    let icon: String
    let title: String
    let description: String
    let color: Color?
    
    init(icon: String, title: String, description: String, color: Color? = nil) {
        self.icon = icon
        self.title = title
        self.description = description
        self.color = color
    }
}

// MARK: - Tab Selector Button
struct TabSelectorButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption)
                
                Text(title)
                    .font(.caption)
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

// MARK: - Instruction Tab View
struct InstructionTabView: View {
    let tab: InstructionTab
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Tab Header
                VStack(spacing: 10) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 50))
                        .foregroundColor(Color(hex: "#fbaa1a"))
                    
                    Text(tab.title)
                        .font(.title2)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(hex: "#f7f7f7"))
                }
                .padding(.top, 20)
                
                // Instructions
                LazyVStack(spacing: 15) {
                    ForEach(Array(tab.content.enumerated()), id: \.offset) { _, item in
                        InstructionCard(item: item)
                    }
                }
                
                Spacer(minLength: 50)
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Instruction Card
struct InstructionCard: View {
    let item: InstructionItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(item.color ?? Color(hex: "#fbaa1a"))
                    .frame(width: 50, height: 50)
                
                Image(systemName: item.icon)
                    .font(.title3)
                    .foregroundColor(Color(hex: "#f7f7f7"))
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.headline)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                Text(item.description)
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    .lineLimit(nil)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color(hex: "#f7f7f7").opacity(0.1), lineWidth: 1)
                )
        )
    }
}

#Preview {
    InstructionsView()
}
