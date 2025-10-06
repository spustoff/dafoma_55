//
//  OnboardingView.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            // Background
            viewModel.currentPageData.backgroundColor
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    
                    Button("Skip") {
                        viewModel.skipOnboarding()
                        isPresented = false
                    }
                    .font(.subheadline)
                    .foregroundColor(Color(hex: "#f7f7f7").opacity(0.8))
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
                
                Spacer()
                
                // Content
                VStack(spacing: 40) {
                    // Icon
                    Image(systemName: viewModel.currentPageData.imageName)
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(Color(hex: "#fbaa1a"))
                        .scaleEffect(1.0)
                        .animation(.easeInOut(duration: 0.5), value: viewModel.currentPage)
                    
                    // Text Content
                    VStack(spacing: 20) {
                        Text(viewModel.currentPageData.title)
                            .font(.largeTitle)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color(hex: "#f7f7f7"))
                            .multilineTextAlignment(.center)
                        
                        Text(viewModel.currentPageData.description)
                            .font(.body)
                            .foregroundColor(Color(hex: "#f7f7f7").opacity(0.9))
                            .multilineTextAlignment(.center)
                            .lineLimit(nil)
                            .padding(.horizontal, 20)
                    }
                    
                    // Interactive Demo (for control page)
                    if viewModel.currentPage == 1 {
                        InteractiveDemo()
                    }
                }
                
                Spacer()
                
                // Bottom Navigation
                VStack(spacing: 30) {
                    // Progress Indicator
                    HStack(spacing: 8) {
                        ForEach(0..<viewModel.pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == viewModel.currentPage ? Color(hex: "#fbaa1a") : Color(hex: "#f7f7f7").opacity(0.3))
                                .frame(width: 10, height: 10)
                                .scaleEffect(index == viewModel.currentPage ? 1.2 : 1.0)
                                .animation(.easeInOut(duration: 0.3), value: viewModel.currentPage)
                        }
                    }
                    
                    // Navigation Buttons
                    HStack(spacing: 20) {
                        // Previous Button
                        if !viewModel.isFirstPage {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    viewModel.previousPage()
                                }
                            }) {
                                HStack {
                                    Image(systemName: "chevron.left")
                                    Text("Previous")
                                }
                                .font(.headline)
                                .foregroundColor(Color(hex: "#f7f7f7"))
                                .padding(.horizontal, 25)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(Color.black.opacity(0.3))
                                )
                            }
                        } else {
                            Spacer()
                                .frame(width: 120) // Maintain layout balance
                        }
                        
                        Spacer()
                        
                        // Next/Get Started Button
                        Button(action: {
                            if viewModel.isLastPage {
                                viewModel.completeOnboarding()
                                isPresented = false
                            } else {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    viewModel.nextPage()
                                }
                            }
                        }) {
                            HStack {
                                Text(viewModel.isLastPage ? "Get Started" : "Next")
                                if !viewModel.isLastPage {
                                    Image(systemName: "chevron.right")
                                }
                            }
                            .font(.headline)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color(hex: "#f7f7f7"))
                            .padding(.horizontal, 25)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color(hex: "#fbaa1a"))
                                    .shadow(color: Color(hex: "#fbaa1a").opacity(0.5), radius: 10)
                            )
                        }
                    }
                    .padding(.horizontal, 30)
                }
                .padding(.bottom, 50)
            }
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    let threshold: CGFloat = 50
                    if value.translation.width > threshold && !viewModel.isFirstPage {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            viewModel.previousPage()
                        }
                    } else if value.translation.width < -threshold && !viewModel.isLastPage {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            viewModel.nextPage()
                        }
                    }
                }
        )
    }
}

// MARK: - Interactive Demo
struct InteractiveDemo: View {
    @State private var ballPosition = CGPoint(x: 100, y: 100)
    @State private var showTapIndicator = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Try it out!")
                .font(.headline)
                .foregroundColor(Color(hex: "#fbaa1a"))
            
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.2))
                    .frame(width: 200, height: 150)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(hex: "#f7f7f7").opacity(0.3), lineWidth: 1)
                    )
                
                // Demo Ball
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "#01ff00"),
                                Color(hex: "#01ff00").opacity(0.7)
                            ],
                            center: .topLeading,
                            startRadius: 2,
                            endRadius: 10
                        )
                    )
                    .frame(width: 20, height: 20)
                    .position(ballPosition)
                    .animation(.easeOut(duration: 0.5), value: ballPosition)
                
                // Tap indicator
                if showTapIndicator {
                    Circle()
                        .stroke(Color(hex: "#fbaa1a"), lineWidth: 2)
                        .frame(width: 30, height: 30)
                        .position(ballPosition)
                        .scaleEffect(showTapIndicator ? 2.0 : 1.0)
                        .opacity(showTapIndicator ? 0.0 : 1.0)
                        .animation(.easeOut(duration: 0.8), value: showTapIndicator)
                }
            }
            .onTapGesture {
                // For iOS 15.6 compatibility, use a fixed position
                ballPosition = CGPoint(x: 100 + Double.random(in: -30...30), y: 75 + Double.random(in: -20...20))
                showTapIndicator = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    showTapIndicator = false
                }
            }
            
            Text("Tap anywhere to move the ball")
                .font(.caption)
                .foregroundColor(Color(hex: "#f7f7f7").opacity(0.7))
        }
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
