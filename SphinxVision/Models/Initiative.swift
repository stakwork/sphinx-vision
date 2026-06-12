import Foundation

public struct Initiative: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String?
    public let workspaceId: String?

    public init(json: [String: Any]) {
        self.id = json["id"] as? String ?? UUID().uuidString
        self.name = json["name"] as? String ?? "Unknown Initiative"
        self.description = json["description"] as? String
        self.workspaceId = json["workspaceId"] as? String ?? json["workspace_id"] as? String
    }
}
