//
//  GroupDetailView.swift
//  Split
//

import SwiftUI
import SwiftData

struct GroupDetailView: View {
    let group: ExpenseGroup
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @Query private var groupMembers: [GroupMember]
    @Query private var people: [Person]
    @Query private var expenses: [Expense]
    @Query private var expenseParticipants: [ExpenseParticipant]
    @Query private var settlements: [Settlement]
    @State private var showAddExpense = false
    @State private var showSettleUp = false
    
    private var memberIds: [UUID] {
        BalanceCalculator.memberIds(of: group.id, members: groupMembers)
    }
    
    private var members: [Person] {
        memberIds.compactMap { peopleLookup[$0] }
    }
    
    private var peopleLookup: [UUID: Person] {
        Dictionary(uniqueKeysWithValues: people.map { ($0.id, $0) })
    }
    
    private var balances: [UUID: Decimal] {
        BalanceCalculator.computeBalances(
            groupId: group.id,
            memberIds: memberIds,
            expenses: expenses,
            expenseParticipants: expenseParticipants,
            settlements: settlements
        )
    }
    
    private var groupExpenses: [Expense] {
        expenses.filter { $0.groupId == group.id }.sorted { $0.date > $1.date }
    }
    
    private var groupSettlements: [Settlement] {
        settlements.filter { $0.groupId == group.id }.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        List {
            Section("Members") {
                ForEach(members, id: \.id) { person in
                    Text(person.name)
                }
            }
            
            Section("Balances") {
                ForEach(memberIds, id: \.self) { pid in
                    if let person = peopleLookup[pid] {
                        HStack {
                            Text(person.name)
                            Spacer()
                            let bal = balances[pid] ?? 0
                            Text(formatMoney(bal, currencyCode: settings.currencyCode))
                                .foregroundStyle(bal >= 0 ? .green : .orange)
                        }
                    }
                }
            }
            
            Section("Expenses") {
                ForEach(groupExpenses) { exp in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(exp.title)
                            Text(peopleLookup[exp.paidByPersonId]?.name ?? "?")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(formatMoney(exp.amount, currencyCode: settings.currencyCode))
                    }
                }
            }
            
            Section("Settlements") {
                ForEach(groupSettlements) { s in
                    Text("\(peopleLookup[s.fromPersonId]?.name ?? "?") paid \(peopleLookup[s.toPersonId]?.name ?? "?") \(formatMoney(s.amount, currencyCode: settings.currencyCode))")
                }
            }
        }
        .navigationTitle(group.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Add Expense") { showAddExpense = true }
                    Button("Settle Up") { showSettleUp = true }
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView(groups: [group], onDismiss: { showAddExpense = false })
        }
        .sheet(isPresented: $showSettleUp) {
            SettleUpView(groups: [group], onDismiss: { showSettleUp = false })
        }
    }
}
