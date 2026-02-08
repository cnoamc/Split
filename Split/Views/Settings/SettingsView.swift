//
//  SettingsView.swift
//  Split
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @State private var showResetAlert = false
    @State private var showRestartAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Preferences") {
                    Picker("Currency", selection: $settings.currencyCode) {
                        ForEach(AppSettings.supportedCurrencies, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                    
                    Toggle("Store data on this device", isOn: $settings.persistData)
                        .onChange(of: settings.persistData) { _, _ in
                            showRestartAlert = true
                        }
                    
                    Text("Changing storage requires app restart.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Section("Data") {
                    Button("Reset all data", role: .destructive) {
                        showResetAlert = true
                    }
                    .accessibilityLabel("Reset all data")
                }
                
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Reset all data?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    resetData()
                }
            } message: {
                Text("This will delete all groups, expenses, and settlements. This cannot be undone.")
            }
            .alert("Restart required", isPresented: $showRestartAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Please close and reopen the app to apply storage changes.")
            }
        }
    }
    
    private func resetData() {
        do {
            try modelContext.delete(model: Person.self)
            try modelContext.delete(model: ExpenseGroup.self)
            try modelContext.delete(model: GroupMember.self)
            try modelContext.delete(model: Expense.self)
            try modelContext.delete(model: ExpenseParticipant.self)
            try modelContext.delete(model: Settlement.self)
            try modelContext.save()
        } catch {
            // Ignore
        }
    }
}
