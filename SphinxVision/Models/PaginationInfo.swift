import Foundation

public struct PaginationInfo: Sendable {
    public let currentPage: Int
    public let totalPages: Int
    public let totalItems: Int
    public let hasMore: Bool

    public init(json: [String: Any]) {
        let page = json["page"] as? Int ?? json["currentPage"] as? Int ?? 1
        let total = json["total"] as? Int ?? json["totalPages"] as? Int ?? 1
        let totalItems = json["totalItems"] as? Int ?? json["total_items"] as? Int ?? 0
        self.currentPage = page
        self.totalPages = total
        self.totalItems = totalItems
        self.hasMore = page < total
    }

    public static var firstPageOnly: PaginationInfo {
        PaginationInfo(json: ["page": 1, "total": 1, "totalItems": 0])
    }
}
