//
//  GroupsView.swift
//  Split
//

import SwiftUI
import SwiftData

struct GroupsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var settings: AppSettings
    @Query(sort: \ExpenseGroup.createdAt, order: .reverse) private var groups: [ExpenseGroup]
    @Query private var groupMembers: [GroupMember]
    @Query private var expenses: [Expense]
    @Query private var expenseParticipants: [ExpenseParticipant]
    @Query private var settlements: [Settlement]
    @Query private var people: [Person]
    @State private var showAddGroup = false
    
    private func memberIds(for group: ExpenseGroup) -> [UUID] {
        BalanceCalculator.memberIds(of: group.id, members: groupMembers)
    }
    
    private func balanceText(for group: ExpenseGroup) -> String {
        let members = memberIds(for: group)
        let balance = BalanceCalculator.yourBalance(
            groupId: group.id,
            memberIds: members,
            expenses: expenses,
            expenseParticipants: expenseParticipants,
            settlements: settlements
        )
        if balance > 0 { return "You are owed \(formatMoney(balance, currencyCode: settings.currencyCode))" }
        if balance < 0 { return "You owe \(formatMoney(-balance, currencyCode: settings.currencyCode))" }
        return "Settled up"
    }
    
    private func balanceColor(for group: ExpenseGroup) -> Color {
        let members = memberIds(for: group)
        let balance = BalanceCalculator.yourBalance(
            groupId: group.id,
            memberIds: members,
            expenses: expenses,
            expenseParticipants: expenseParticipants,
            settlements: settlements
        )
        if balance > 0 { return .green }
        if balance < 0 { return .orange }
        return .secondary
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if groups.isEmpty {
                    ContentUnavailableView(
                        "No groups",
                        systemImage: "person.3",
                        description: Text("Create a group to start splitting expenses.")
                    )
                } else {
                    List {
                        ForEach(groups) { group in
                            NavigationLink(destination: GroupDetailView(group: group)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(group.name)
                                        .font(.headline)
                                    HStack {
                                        Text("\(memberIds(for: group).count) members")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                        Spacer()
                                        Text(balanceText(for: group))
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundStyle(balanceColor(for: group))
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Groups")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddGroup = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("Add group")
                }
            }
            .sheet(isPresented: $showAddGroup) {
                AddGroupView(onDismiss: { showAddGroup = false })
            }
        }
    }
}
