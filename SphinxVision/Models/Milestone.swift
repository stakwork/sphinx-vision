import Foundation

public struct Milestone: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let initiativeId: String
    public let order: Int
    public let dueDate: String?

    public init(json: [String: Any]) {
        self.id = json["id"] as? String ?? UUID().uuidString
        self.name = json["name"] as? String ?? "Unknown Milestone"
        self.initiativeId = json["initiativeId"] as? String ?? json["initiative_id"] as? String ?? ""
        self.order = json["order"] as? Int ?? 0
        self.dueDate = json["dueDate"] as? String ?? json["due_date"] as? String
    }
}
