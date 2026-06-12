import SwiftUI

struct MilestoneNodeView: View {
    let milestone: Milestone

    var body: some View {
        NodeCardView(
            title: milestone.name,
            subtitle: milestone.dueDate.map { "Due: \($0)" } ?? "",
            icon: "diamond",
            accentColor: .indigo,
            statusBadge: nil,
            priorityBadge: nil,
            assigneeInitials: nil
        )
    }
}

#if DEBUG
#Preview {
    MilestoneNodeView(milestone: Milestone(json: ["id": "ms-1", "name": "Alpha Release", "initiativeId": "init-1", "order": 1, "dueDate": "2025-06-01"]))
}
#endif
