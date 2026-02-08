//
//  AddGroupView.swift
//  Split
//

import SwiftUI
import SwiftData

struct AddGroupView: View {
    let onDismiss: () -> Void
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var groupName = ""
    @State private var memberNames: [String] = ["", ""]
    
    private var validNames: [String] {
        memberNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Group name") {
                    TextField("e.g. Weekend Trip", text: $groupName)
                }
                Section("Members") {
                    ForEach(0..<memberNames.count, id: \.self) { i in
                        TextField("Person \(i + 1)", text: $memberNames[i])
                    }
                    Button("Add member") {
                        memberNames.append("")
                    }
                }
            }
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createGroup()
                        onDismiss()
                        dismiss()
                    }
                    .disabled(groupName.trimmingCharacters(in: .whitespaces).isEmpty || validNames.count < 2)
                }
            }
        }
    }
    
    private func createGroup() {
        let name = groupName.trimmingCharacters(in: .whitespaces)
        let names = validNames
        guard names.count >= 2, !name.isEmpty else { return }
        
        let group = ExpenseGroup(name: name)
        modelContext.insert(group)
        
        for n in names {
            let person = Person(name: n.trimmingCharacters(in: .whitespaces))
            modelContext.insert(person)
            let gm = GroupMember(groupId: group.id, personId: person.id)
            modelContext.insert(gm)
        }
        
        try? modelContext.save()
    }
}
