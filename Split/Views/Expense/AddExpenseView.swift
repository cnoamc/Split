//
//  AddExpenseView.swift
//  Split
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    let groups: [ExpenseGroup]
    let onDismiss: () -> Void
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @Query private var groupMembers: [GroupMember]
    @Query private var people: [Person]
    
    @State private var selectedGroup: ExpenseGroup?
    @State private var title = ""
    @State private var amountText = ""
    @State private var paidByPersonId: UUID?
    @State private var selectedParticipantIds: Set<UUID> = []
    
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
    
    private var amount: Decimal? {
        Decimal(string: amountText)
    }
    
    private var sharePerPerson: Decimal? {
        guard let amt = amount, amt > 0, !selectedParticipantIds.isEmpty else { return nil }
        return amt / Decimal(selectedParticipantIds.count)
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
                            paidByPersonId = ids.first
                            selectedParticipantIds = Set(ids)
                        }
                    }
                }
                
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                }
                
                if let g = selectedGroup {
                    Section("Paid by") {
                        Picker("Paid by", selection: $paidByPersonId) {
                            ForEach(members, id: \.id) { p in
                                Text(p.name).tag(p.id as UUID?)
                            }
                        }
                    }
                    
                    Section("Participants (equal split)") {
                        ForEach(members, id: \.id) { p in
                            Toggle(p.name, isOn: Binding(
                                get: { selectedParticipantIds.contains(p.id) },
                                set: { if $0 { selectedParticipantIds.insert(p.id) } else { selectedParticipantIds.remove(p.id) } }
                            ))
                        }
                        if let share = sharePerPerson {
                            Text("\(formatMoney(share, currencyCode: settings.currencyCode)) per person")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                selectedGroup = selectedGroup ?? groups.first
                if let g = selectedGroup {
                    paidByPersonId = memberIds.first
                    selectedParticipantIds = Set(memberIds)
                }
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
        guard let g = selectedGroup,
              let paidBy = paidByPersonId,
              let amt = amount,
              amt > 0,
              !title.trimmingCharacters(in: .whitespaces).isEmpty,
              !selectedParticipantIds.isEmpty else { return false }
        return true
    }
    
    private func save() {
        guard let g = selectedGroup,
              let paidBy = paidByPersonId,
              let amt = amount,
              amt > 0,
              !selectedParticipantIds.isEmpty else { return }
        
        let expense = Expense(
            groupId: g.id,
            title: title.trimmingCharacters(in: .whitespaces),
            amount: amt,
            paidByPersonId: paidBy
        )
        modelContext.insert(expense)
        
        for pid in selectedParticipantIds {
            let ep = ExpenseParticipant(expenseId: expense.id, personId: pid)
            modelContext.insert(ep)
        }
        
        try? modelContext.save()
    }
}
