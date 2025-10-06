//
//  OnboardingViewModel.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

struct OnboardingPage {
    let id: Int
    let title: String
    let description: String
    let imageName: String
    let backgroundColor: Color
}

class OnboardingViewModel: ObservableObject {
    @Published var currentPage: Int = 0
    @Published var isCompleted: Bool = false
    
    private let appStorageManager = AppStorageManager.shared
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            title: "Welcome to ColorBounce Quest",
            description: "Experience the ultimate bouncing ball adventure! Navigate through challenging levels and collect points.",
            imageName: "gamecontroller.fill",
            backgroundColor: Color(hex: "#2490ad")
        ),
        OnboardingPage(
            id: 1,
            title: "Master the Controls",
            description: "Tap anywhere on the screen to apply force to your ball. The further from the ball, the stronger the force!",
            imageName: "hand.tap.fill",
            backgroundColor: Color(hex: "#3c166d")
        ),
        OnboardingPage(
            id: 2,
            title: "Collect & Avoid",
            description: "Collect orange gems to score points and avoid pink obstacles. Each level gets progressively harder!",
            imageName: "star.fill",
            backgroundColor: Color(hex: "#1a2962")
        ),
        OnboardingPage(
            id: 3,
            title: "Ready to Play?",
            description: "You're all set! Customize your settings and start your bouncing adventure. Good luck!",
            imageName: "play.fill",
            backgroundColor: Color(hex: "#2490ad")
        )
    ]
    
    init() {
        loadOnboardingState()
    }
    
    private func loadOnboardingState() {
        currentPage = appStorageManager.currentOnboardingPage
        isCompleted = appStorageManager.hasCompletedOnboarding
    }
    
    func nextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
            appStorageManager.currentOnboardingPage = currentPage
        }
    }
    
    func previousPage() {
        if currentPage > 0 {
            currentPage -= 1
            appStorageManager.currentOnboardingPage = currentPage
        }
    }
    
    func goToPage(_ page: Int) {
        if page >= 0 && page < pages.count {
            currentPage = page
            appStorageManager.currentOnboardingPage = currentPage
        }
    }
    
    func completeOnboarding() {
        isCompleted = true
        appStorageManager.hasCompletedOnboarding = true
        appStorageManager.currentOnboardingPage = 0
    }
    
    func resetOnboarding() {
        currentPage = 0
        isCompleted = false
        appStorageManager.resetOnboarding()
    }
    
    func skipOnboarding() {
        completeOnboarding()
    }
    
    var isFirstPage: Bool {
        return currentPage == 0
    }
    
    var isLastPage: Bool {
        return currentPage == pages.count - 1
    }
    
    var currentPageData: OnboardingPage {
        return pages[currentPage]
    }
    
    var progress: Double {
        return Double(currentPage + 1) / Double(pages.count)
    }
    
    var progressText: String {
        return "\(currentPage + 1) of \(pages.count)"
    }
    
    func shouldShowOnboarding() -> Bool {
        return !appStorageManager.hasCompletedOnboarding
    }
}
