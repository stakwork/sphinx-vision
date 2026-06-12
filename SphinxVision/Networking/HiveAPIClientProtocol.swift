import Foundation

public protocol HiveAPIClientProtocol {
    func fetchWorkspaces(token: String) async throws -> [Workspace]
    func fetchInitiatives(orgLogin: String, token: String) async throws -> [Initiative]
    func fetchMilestones(orgLogin: String, initiativeId: String, token: String) async throws -> [Milestone]
    func fetchFeatures(workspaceSlug: String, page: Int, token: String) async throws -> ([HiveFeature], PaginationInfo)
    func fetchTasks(workspaceSlug: String, featureId: String, token: String) async throws -> ([WorkspaceTask], PaginationInfo)
}
