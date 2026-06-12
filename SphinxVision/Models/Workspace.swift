import Foundation

public struct Workspace: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let slug: String?
    public let orgLogin: String?
    public let logoUrl: String?

    public init(json: [String: Any]) {
        self.id = json["id"] as? String ?? UUID().uuidString
        self.name = json["name"] as? String ?? "Unknown Workspace"
        self.slug = json["slug"] as? String
        // Try "orgLogin" first, fallback to "githubLogin"
        if let orgLogin = json["orgLogin"] as? String, !orgLogin.isEmpty {
            self.orgLogin = orgLogin
        } else if let githubLogin = json["githubLogin"] as? String, !githubLogin.isEmpty {
            self.orgLogin = githubLogin
        } else {
            self.orgLogin = nil
        }
        self.logoUrl = json["logoUrl"] as? String ?? json["logo_url"] as? String
    }
}
