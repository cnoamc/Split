//
//  SplitApp.swift
//  Split
//

import SwiftUI
import SwiftData

@main
struct SplitApp: App {
    @StateObject private var appSettings = AppSettings()
    
    private var modelContainer: ModelContainer {
        let schema = Schema([
            Person.self,
            ExpenseGroup.self,
            GroupMember.self,
            Expense.self,
            ExpenseParticipant.self,
            Settlement.self
        ])
        let persistData = UserDefaults.standard.object(forKey: "persistData") as? Bool ?? true
        let config = ModelConfiguration(isStoredInMemoryOnly: !persistData)
        return try! ModelContainer(for: schema, configurations: [config])
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appSettings)
        }
        .modelContainer(modelContainer)
    }
}
