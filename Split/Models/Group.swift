//
//  Group.swift
//  Split
//

import Foundation
import SwiftData

@Model
final class ExpenseGroup {
    @Attribute(.unique) var id: UUID
    var name: String
    var createdAt: Date
    
    init(id: UUID = UUID(), name: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}
