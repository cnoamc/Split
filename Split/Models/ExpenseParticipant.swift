//
//  ExpenseParticipant.swift
//  Split
//

import Foundation
import SwiftData

@Model
final class ExpenseParticipant {
    @Attribute(.unique) var id: UUID
    var expenseId: UUID
    var personId: UUID
    
    init(id: UUID = UUID(), expenseId: UUID, personId: UUID) {
        self.id = id
        self.expenseId = expenseId
        self.personId = personId
    }
}
