import Foundation

public struct WorkspaceTask: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String?
    public let status: String?
    public let priority: String?
    public let featureId: String?
    public let workspaceId: String?
    public let assigneeName: String?
    public let dependsOnTaskIds: [String]

    public init(json: [String: Any]) {
        self.id = json["id"] as? String ?? UUID().uuidString
        self.name = json["name"] as? String ?? "Unknown Task"
        self.description = json["description"] as? String
        self.status = json["status"] as? String ?? "TODO"
        self.priority = json["priority"] as? String ?? "MEDIUM"
        self.featureId = json["featureId"] as? String ?? json["feature_id"] as? String
        self.workspaceId = json["workspaceId"] as? String ?? json["workspace_id"] as? String
        self.assigneeName = json["assigneeName"] as? String ?? json["assignee_name"] as? String
        if let deps = json["dependsOnTaskIds"] as? [String] {
            self.dependsOnTaskIds = deps
        } else if let deps = json["depends_on_task_ids"] as? [String] {
            self.dependsOnTaskIds = deps
        } else {
            self.dependsOnTaskIds = []
        }
    }
}
