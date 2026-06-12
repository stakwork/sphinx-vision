import SwiftUI

struct FeatureNodeView: View {
    let feature: HiveFeature

    var body: some View {
        NodeCardView(
            title: feature.name,
            subtitle: feature.brief ?? "",
            icon: "puzzlepiece",
            accentColor: .purple,
            statusBadge: feature.status,
            priorityBadge: feature.priority,
            assigneeInitials: initials(from: feature.assigneeName)
        )
    }

    private func initials(from name: String?) -> String? {
        guard let name = name, !name.isEmpty else { return nil }
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first.map(String.init) }
        return letters.joined().uppercased()
    }
}

#if DEBUG
#Preview {
    FeatureNodeView(feature: HiveFeature(json: ["id": "feat-1", "name": "Login Flow", "status": "IN_PROGRESS", "priority": "HIGH", "assigneeName": "Alice Smith"]))
}
#endif
