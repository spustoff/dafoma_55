//
//  ColorBounceQuestApp.swift
//  dafoma_55
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

@main
struct ColorBounceQuestApp: App {
    @StateObject private var appStorageManager = AppStorageManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    appStorageManager.initializeDefaultValues()
                }
        }
    }
}
