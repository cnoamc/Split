//
//  GroupMember.swift
//  Split
//

import Foundation
import SwiftData

@Model
final class GroupMember {
    @Attribute(.unique) var id: UUID
    var groupId: UUID
    var personId: UUID
    
    init(id: UUID = UUID(), groupId: UUID, personId: UUID) {
        self.id = id
        self.groupId = groupId
        self.personId = personId
    }
}
