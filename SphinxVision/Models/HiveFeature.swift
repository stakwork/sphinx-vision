import Foundation

public struct HiveFeature: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let brief: String?
    public let status: String?
    public let priority: String?
    public let workspaceId: String?
    public let initiativeId: String?
    public let milestoneId: String?
    public let assigneeName: String?

    public init(json: [String: Any]) {
        self.id = json["id"] as? String ?? UUID().uuidString
        self.name = json["name"] as? String ?? "Unknown Feature"
        self.brief = json["brief"] as? String
        self.status = json["status"] as? String
        self.priority = json["priority"] as? String
        self.workspaceId = json["workspaceId"] as? String ?? json["workspace_id"] as? String
        self.initiativeId = json["initiativeId"] as? String ?? json["initiative_id"] as? String
        self.milestoneId = json["milestoneId"] as? String ?? json["milestone_id"] as? String
        self.assigneeName = json["assigneeName"] as? String ?? json["assignee_name"] as? String
    }
}
