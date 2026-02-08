//
//  RootView.swift
//  Split
//

import SwiftUI
import SwiftData

struct RootView: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    
    var body: some View {
        if hasSeenWelcome {
            MainTabView()
        } else {
            WelcomeView(onGetStarted: {
                hasSeenWelcome = true
            })
        }
    }
}
