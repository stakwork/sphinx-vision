import SwiftUI

struct InitiativeNodeView: View {
    let initiative: Initiative

    var body: some View {
        NodeCardView(
            title: initiative.name,
            subtitle: initiative.description ?? "",
            icon: "flag",
            accentColor: .cyan,
            statusBadge: nil,
            priorityBadge: nil,
            assigneeInitials: nil
        )
    }
}

#if DEBUG
#Preview {
    InitiativeNodeView(initiative: Initiative(json: ["id": "init-1", "name": "Core Infrastructure", "description": "Foundation systems"]))
}
#endif
