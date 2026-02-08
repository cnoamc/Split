//
//  HomeView.swift
//  Split
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @Query(sort: \ExpenseGroup.createdAt, order: .reverse) private var groups: [ExpenseGroup]
    @Query private var expenses: [Expense]
    @Query private var expenseParticipants: [ExpenseParticipant]
    @Query private var settlements: [Settlement]
    @Query private var groupMembers: [GroupMember]
    @Query private var people: [Person]
    @State private var showAddGroup = false
    @State private var showAddExpense = false
    
    private var peopleLookup: [UUID: Person] {
        Dictionary(uniqueKeysWithValues: people.map { ($0.id, $0) })
    }
    
    private var groupLookup: [UUID: ExpenseGroup] {
        Dictionary(uniqueKeysWithValues: groups.map { ($0.id, $0) })
    }
    
    private var recentItems: [(id: UUID, date: Date, title: String, subtitle: String, amount: Decimal, isExpense: Bool)] {
        var items: [(UUID, Date, String, String, Decimal, Bool)] = []
        for exp in expenses {
            items.append((
                exp.id,
                exp.date,
                exp.title,
                groupLookup[exp.groupId]?.name ?? "Unknown",
                exp.amount,
                true
            ))
        }
        for s in settlements {
            let from = peopleLookup[s.fromPersonId]?.name ?? "?"
            let to = peopleLookup[s.toPersonId]?.name ?? "?"
            items.append((s.id, s.date, "\(from) paid \(to)", "Settlement", s.amount, false))
        }
        return items.sorted { $0.1 > $1.1 }.prefix(3).map { ($0.0, $0.1, $0.2, $0.3, $0.4, $0.5) }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section("Quick actions") {
                    Button("Create Group") {
                        showAddGroup = true
                    }
                    .accessibilityLabel("Create Group")
                    
                    Button("Add Expense") {
                        showAddExpense = true
                    }
                    .disabled(groups.isEmpty)
                    .accessibilityLabel("Add Expense")
                }
                
                Section("Recent activity") {
                    if recentItems.isEmpty {
                        Text("No activity yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(recentItems, id: \.id) { item in
                            HStack {
                                Image(systemName: item.isExpense ? "dollarsign.circle" : "checkmark.circle")
                                    .foregroundStyle(.tint)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.subheadline)
                                    Text(item.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(item.date, style: .date)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                }
                                Spacer()
                                Text(formatMoney(item.amount, currencyCode: settings.currencyCode))
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Home")
            .sheet(isPresented: $showAddGroup) {
                AddGroupView(onDismiss: { showAddGroup = false })
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView(groups: groups, onDismiss: { showAddExpense = false })
            }
        }
    }
}
