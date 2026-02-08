//
//  Settlement.swift
//  Split
//

import Foundation
import SwiftData

@Model
final class Settlement {
    @Attribute(.unique) var id: UUID
    var groupId: UUID
    var fromPersonId: UUID
    var toPersonId: UUID
    var amount: Decimal
    var date: Date
    
    init(
        id: UUID = UUID(),
        groupId: UUID,
        fromPersonId: UUID,
        toPersonId: UUID,
        amount: Decimal,
        date: Date = Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.fromPersonId = fromPersonId
        self.toPersonId = toPersonId
        self.amount = amount
        self.date = date
    }
}
