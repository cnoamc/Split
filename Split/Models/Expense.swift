//
//  Expense.swift
//  Split
//

import Foundation
import SwiftData

@Model
final class Expense {
    @Attribute(.unique) var id: UUID
    var groupId: UUID
    var title: String
    var amount: Decimal
    var paidByPersonId: UUID
    var date: Date
    
    init(
        id: UUID = UUID(),
        groupId: UUID,
        title: String,
        amount: Decimal,
        paidByPersonId: UUID,
        date: Date = Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.title = title
        self.amount = amount
        self.paidByPersonId = paidByPersonId
        self.date = date
    }
}
