import SwiftUI

struct TaskNodeView: View {
    let task: WorkspaceTask

    private var accentColor: Color {
        switch task.status {
        case "IN_PROGRESS": return .blue
        case "DONE": return .green
        case "BLOCKED": return .red
        case "CANCELLED": return .secondary
        default: return .secondary // TODO
        }
    }

    private var shadowColor: Color? {
        task.status == "IN_PROGRESS" ? .blue.opacity(0.6) : nil
    }

    private var dimmed: Bool {
        task.status == "CANCELLED"
    }

    var body: some View {
        NodeCardView(
            title: task.name,
            subtitle: task.description ?? "",
            icon: "checklist",
            accentColor: accentColor,
            statusBadge: task.status,
            priorityBadge: task.priority,
            assigneeInitials: initials(from: task.assigneeName)
        )
        .opacity(dimmed ? 0.35 : 1.0)
        .shadow(color: shadowColor ?? .clear, radius: shadowColor != nil ? 10 : 0)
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
    VStack(spacing: 16) {
        TaskNodeView(task: WorkspaceTask(json: ["id": "t1", "name": "Design auth flow", "status": "TODO", "priority": "MEDIUM"]))
        TaskNodeView(task: WorkspaceTask(json: ["id": "t2", "name": "Implement API", "status": "IN_PROGRESS", "priority": "HIGH", "assigneeName": "Bob Jones"]))
        TaskNodeView(task: WorkspaceTask(json: ["id": "t3", "name": "Write tests", "status": "DONE", "priority": "LOW"]))
        TaskNodeView(task: WorkspaceTask(json: ["id": "t4", "name": "Deploy service", "status": "BLOCKED", "priority": "CRITICAL"]))
        TaskNodeView(task: WorkspaceTask(json: ["id": "t5", "name": "Old task", "status": "CANCELLED", "priority": "LOW"]))
    }
}
#endif
