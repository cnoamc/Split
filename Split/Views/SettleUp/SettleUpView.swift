//
//  SettleUpView.swift
//  Split
//

import SwiftUI
import SwiftData

struct SettleUpView: View {
    let groups: [ExpenseGroup]
    let onDismiss: () -> Void
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @Query private var groupMembers: [GroupMember]
    @Query private var people: [Person]
    @Query private var expenses: [Expense]
    @Query private var expenseParticipants: [ExpenseParticipant]
    @Query private var settlements: [Settlement]
    
    @State private var selectedGroup: ExpenseGroup?
    @State private var fromPersonId: UUID?
    @State private var toPersonId: UUID?
    @State private var amountText = ""
    
    private var memberIds: [UUID] {
        guard let g = selectedGroup else { return [] }
        return BalanceCalculator.memberIds(of: g.id, members: groupMembers)
    }
    
    private var members: [Person] {
        memberIds.compactMap { peopleLookup[$0] }
    }
    
    private var peopleLookup: [UUID: Person] {
        Dictionary(uniqueKeysWithValues: people.map { ($0.id, $0) })
    }
    
    private var suggestedAmount: Decimal? {
        guard let g = selectedGroup, let from = fromPersonId else { return nil }
        let balances = BalanceCalculator.computeBalances(
            groupId: g.id,
            memberIds: memberIds,
            expenses: expenses,
            expenseParticipants: expenseParticipants,
            settlements: settlements
        )
        let fromBalance = balances[from] ?? 0
        if fromBalance < 0 { return -fromBalance }
        return nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Group") {
                    Picker("Group", selection: $selectedGroup) {
                        Text("Select").tag(nil as ExpenseGroup?)
                        ForEach(groups) { g in
                            Text(g.name).tag(g as ExpenseGroup?)
                        }
                    }
                    .onChange(of: selectedGroup) { _, new in
                        if let g = new {
                            let ids = BalanceCalculator.memberIds(of: g.id, members: groupMembers)
                            fromPersonId = ids.first
                            toPersonId = ids.dropFirst().first
                        }
                    }
                }
                
                if selectedGroup != nil {
                    Section("From (pays)") {
                        Picker("From", selection: $fromPersonId) {
                            ForEach(members, id: \.id) { p in
                                Text(p.name).tag(p.id as UUID?)
                            }
                        }
                    }
                    
                    Section("To (receives)") {
                        Picker("To", selection: $toPersonId) {
                            ForEach(members, id: \.id) { p in
                                Text(p.name).tag(p.id as UUID?)
                            }
                        }
                    }
                    
                    Section("Amount") {
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                        if let sug = suggestedAmount {
                            Button("Use suggested (\(formatMoney(sug, currencyCode: settings.currencyCode)))") {
                                amountText = "\(sug)"
                            }
                        }
                    }
                }
            }
            .navigationTitle("Settle Up")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                selectedGroup = selectedGroup ?? groups.first
                fromPersonId = memberIds.first
                toPersonId = memberIds.dropFirst().first
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onDismiss()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        onDismiss()
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private var isValid: Bool {
        guard selectedGroup != nil,
              let from = fromPersonId,
              let to = toPersonId,
              from != to,
              let amt = Decimal(string: amountText),
              amt > 0 else { return false }
        return true
    }
    
    private func save() {
        guard let g = selectedGroup,
              let from = fromPersonId,
              let to = toPersonId,
              from != to,
              let amt = Decimal(string: amountText),
              amt > 0 else { return }
        
        let s = Settlement(groupId: g.id, fromPersonId: from, toPersonId: to, amount: amt)
        modelContext.insert(s)
        try? modelContext.save()
    }
}
