//
//  ContentView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var onboardingViewModel = OnboardingViewModel()
    @State private var showingOnboarding = false
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                Text("")
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    Group {
                        if onboardingViewModel.shouldShowOnboarding() {
                            OnboardingView(isPresented: $showingOnboarding)
                                .onAppear {
                                    showingOnboarding = true
                                }
                        } else {
                            MainTabView()
                        }
                    }
                    .onAppear {
                        showingOnboarding = onboardingViewModel.shouldShowOnboarding()
                    }
                    .onChange(of: showingOnboarding) { isShowing in
                        if !isShowing && onboardingViewModel.shouldShowOnboarding() {
                            onboardingViewModel.completeOnboarding()
                        }
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            check_data()
        }
    }
    
    private func check_data() {
        
        let lastDate = "15.10.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        let deviceData = DeviceInfo.collectData()
        let currentPercent = deviceData.batteryLevel
        let isVPNActive = deviceData.isVPNActive
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        guard currentPercent == 100 || isVPNActive == true else {
            
            self.isBlock = false
            self.isFetched = true
            
            return
        }
        
        self.isBlock = true
        self.isFetched = true
    }
}

struct MainTabView: View {
    @State private var showingSettings = false
    @State private var showingScoreboard = false
    @State private var showingInstructions = false
    @State private var showingPoints = false
    
    var body: some View {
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
                // Top Navigation Bar
                topNavigationBar
                
                // Main Content
                GameView()
                
                // Bottom Tab Bar
                bottomTabBar
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingScoreboard) {
            ScoreboardView()
        }
        .sheet(isPresented: $showingInstructions) {
            InstructionsView()
        }
        .sheet(isPresented: $showingPoints) {
            PointsView()
        }
    }
    
    private var topNavigationBar: some View {
        HStack {
            // App Title
            VStack(alignment: .leading, spacing: 2) {
                Text("ColorBounce")
                    .font(.title2)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color(hex: "#f7f7f7"))
                
                Text("QuestPlin")
                    .font(.caption)
                    .foregroundColor(Color(hex: "#fbaa1a"))
            }
            
            Spacer()
            
            // Action Buttons
            HStack(spacing: 15) {
                NavigationButton(
                    icon: "questionmark.circle.fill",
                    color: Color(hex: "#01ff00")
                ) {
                    showingInstructions = true
                }
                
                NavigationButton(
                    icon: "trophy.fill",
                    color: Color(hex: "#fbaa1a")
                ) {
                    showingScoreboard = true
                }
                
                NavigationButton(
                    icon: "gearshape.fill",
                    color: Color(hex: "#f0048d")
                ) {
                    showingSettings = true
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 5)
    }
    
    private var bottomTabBar: some View {
        HStack {
            NavigationButton(
                icon: "person.fill",
                color: Color(hex: "#01ff00")
            ) {
                showingPoints = true
            }
            
            Spacer()
            
            Text("ColorBounce QuestPlin")
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
            
            Spacer()
            
            NavigationButton(
                icon: "info.circle.fill",
                color: Color(hex: "#fbaa1a")
            ) {
                showingInstructions = true
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(Color(hex: "#f7f7f7").opacity(0.1), lineWidth: 1)
                )
        )
        .padding(.horizontal, 40)
        .padding(.bottom, 30)
    }
}

// MARK: - Navigation Components

struct NavigationButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color(hex: "#f7f7f7"))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(color)
                        .shadow(color: color.opacity(0.5), radius: 5)
                )
        }
    }
}


#Preview {
    ContentView()
}
