//
//  BalanceCalculator.swift
//  Split
//
//  Equal split only. Positive = owed, negative = owes.
//

import Foundation
import SwiftData

struct BalanceCalculator {
    
    /// Members of a group (person IDs)
    static func memberIds(of groupId: UUID, members: [GroupMember]) -> [UUID] {
        members.filter { $0.groupId == groupId }.map { $0.personId }
    }
    
    /// Balances per person. Positive = others owe them. Negative = they owe others.
    static func computeBalances(
        groupId: UUID,
        memberIds: [UUID],
        expenses: [Expense],
        expenseParticipants: [ExpenseParticipant],
        settlements: [Settlement]
    ) -> [UUID: Decimal] {
        var net: [UUID: Decimal] = [:]
        for id in memberIds {
            net[id] = 0
        }
        
        // Expenses: equal split
        let groupExpenses = expenses.filter { $0.groupId == groupId }
        for exp in groupExpenses {
            let participants = expenseParticipants.filter { $0.expenseId == exp.id }.map { $0.personId }
            guard !participants.isEmpty else { continue }
            let share = exp.amount / Decimal(participants.count)
            
            net[exp.paidByPersonId, default: 0] += exp.amount
            for pid in participants {
                net[pid, default: 0] -= share
            }
        }
        
        // Settlements: from pays to
        let groupSettlements = settlements.filter { $0.groupId == groupId }
        for s in groupSettlements {
            net[s.fromPersonId, default: 0] -= s.amount
            net[s.toPersonId, default: 0] += s.amount
        }
        
        return net
    }
    
    /// Balance for first member (used as "you" for display)
    static func yourBalance(
        groupId: UUID,
        memberIds: [UUID],
        expenses: [Expense],
        expenseParticipants: [ExpenseParticipant],
        settlements: [Settlement]
    ) -> Decimal {
        guard let youId = memberIds.first else { return 0 }
        let balances = computeBalances(groupId: groupId, memberIds: memberIds, expenses: expenses, expenseParticipants: expenseParticipants, settlements: settlements)
        return balances[youId] ?? 0
    }
}
