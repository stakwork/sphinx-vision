import SwiftUI

struct WorkspaceNodeView: View {
    let workspace: Workspace

    var body: some View {
        NodeCardView(
            title: workspace.name,
            subtitle: workspace.slug ?? "",
            icon: "building.2",
            accentColor: .teal,
            statusBadge: nil,
            priorityBadge: nil,
            assigneeInitials: nil
        )
    }
}

#if DEBUG
#Preview {
    WorkspaceNodeView(workspace: Workspace(json: ["id": "ws-1", "name": "Acme Platform", "slug": "acme-platform", "orgLogin": "acme"]))
}
#endif
