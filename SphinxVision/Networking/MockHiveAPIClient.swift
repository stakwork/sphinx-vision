import Foundation

#if DEBUG
public final class MockHiveAPIClient: HiveAPIClientProtocol {

    // MARK: - Workspaces

    public func fetchWorkspaces(token: String) async throws -> [Workspace] {
        return [
            Workspace(json: ["id": "ws-1", "name": "Acme Platform", "slug": "acme-platform", "orgLogin": "acme", "logoUrl": ""]),
            Workspace(json: ["id": "ws-2", "name": "Beta Projects", "slug": "beta-projects", "orgLogin": "beta", "logoUrl": ""])
        ]
    }

    // MARK: - Initiatives

    public func fetchInitiatives(orgLogin: String, token: String) async throws -> [Initiative] {
        let prefix = orgLogin == "acme" ? "acme" : "beta"
        return [
            Initiative(json: ["id": "\(prefix)-init-1", "name": "Core Infrastructure", "description": "Foundation systems", "workspaceId": orgLogin == "acme" ? "ws-1" : "ws-2"]),
            Initiative(json: ["id": "\(prefix)-init-2", "name": "User Experience", "description": "UX improvements", "workspaceId": orgLogin == "acme" ? "ws-1" : "ws-2"]),
            Initiative(json: ["id": "\(prefix)-init-3", "name": "Data Platform", "description": "Data pipeline work", "workspaceId": orgLogin == "acme" ? "ws-1" : "ws-2"])
        ]
    }

    // MARK: - Milestones

    public func fetchMilestones(orgLogin: String, initiativeId: String, token: String) async throws -> [Milestone] {
        return [
            Milestone(json: ["id": "\(initiativeId)-ms-1", "name": "Alpha Release", "initiativeId": initiativeId, "order": 1, "dueDate": "2025-06-01"]),
            Milestone(json: ["id": "\(initiativeId)-ms-2", "name": "Beta Release", "initiativeId": initiativeId, "order": 2, "dueDate": "2025-09-01"])
        ]
    }

    // MARK: - Features

    public func fetchFeatures(workspaceSlug: String, page: Int, token: String) async throws -> ([HiveFeature], PaginationInfo) {
        // Build a flat list of features across initiatives/milestones for this workspace
        let wsId = workspaceSlug == "acme-platform" ? "ws-1" : "ws-2"
        let prefix = workspaceSlug == "acme-platform" ? "acme" : "beta"

        var features: [HiveFeature] = []
        let initiativeIds = ["\(prefix)-init-1", "\(prefix)-init-2", "\(prefix)-init-3"]
        for initId in initiativeIds {
            let milestoneIds = ["\(initId)-ms-1", "\(initId)-ms-2"]
            for msId in milestoneIds {
                for i in 1...3 {
                    let featureId = "\(msId)-feat-\(i)"
                    features.append(HiveFeature(json: [
                        "id": featureId,
                        "name": "Feature \(i) in \(msId)",
                        "status": ["TODO", "IN_PROGRESS", "DONE"][i % 3],
                        "priority": ["LOW", "MEDIUM", "HIGH"][i % 3],
                        "workspaceId": wsId,
                        "initiativeId": initId,
                        "milestoneId": msId,
                        "assigneeName": i == 1 ? "Alice Smith" : (i == 2 ? "Bob Jones" : "")
                    ]))
                }
            }
        }
        let pagination = PaginationInfo(json: ["page": 1, "total": 1, "totalItems": features.count])
        return (features, pagination)
    }

    // MARK: - Tasks

    public func fetchTasks(workspaceSlug: String, featureId: String, token: String) async throws -> ([WorkspaceTask], PaginationInfo) {
        let statuses = ["TODO", "IN_PROGRESS", "DONE", "BLOCKED", "CANCELLED"]
        let priorities = ["LOW", "MEDIUM", "HIGH", "CRITICAL"]

        var tasks: [WorkspaceTask] = []
        let taskCount = featureId.hasSuffix("-feat-1") ? 4 : 3
        for i in 1...taskCount {
            let taskId = "\(featureId)-task-\(i)"
            tasks.append(WorkspaceTask(json: [
                "id": taskId,
                "name": "Task \(i) of \(featureId)",
                "description": "Implement task \(i)",
                "status": statuses[i % statuses.count],
                "priority": priorities[i % priorities.count],
                "featureId": featureId,
                "workspaceId": workspaceSlug == "acme-platform" ? "ws-1" : "ws-2",
                "assigneeName": i % 2 == 0 ? "Alice Smith" : "",
                // ~30% have dependencies: task 3 depends on task 1 within same feature
                "dependsOnTaskIds": i == 3 ? ["\(featureId)-task-1"] : []
            ]))
        }
        let pagination = PaginationInfo(json: ["page": 1, "total": 1, "totalItems": tasks.count])
        return (tasks, pagination)
    }
}

/// A mock client that always throws on fetchWorkspaces — used for error-state tests.
public final class FailingMockHiveAPIClient: HiveAPIClientProtocol {
    public func fetchWorkspaces(token: String) async throws -> [Workspace] {
        throw HiveAPIError.networkError(URLError(.notConnectedToInternet))
    }
    public func fetchInitiatives(orgLogin: String, token: String) async throws -> [Initiative] { [] }
    public func fetchMilestones(orgLogin: String, initiativeId: String, token: String) async throws -> [Milestone] { [] }
    public func fetchFeatures(workspaceSlug: String, page: Int, token: String) async throws -> ([HiveFeature], PaginationInfo) { ([], .firstPageOnly) }
    public func fetchTasks(workspaceSlug: String, featureId: String, token: String) async throws -> ([WorkspaceTask], PaginationInfo) { ([], .firstPageOnly) }
}

/// A mock client that returns a workspace with nil orgLogin — used for gap-handling tests.
public final class NilOrgLoginMockHiveAPIClient: HiveAPIClientProtocol {
    public func fetchWorkspaces(token: String) async throws -> [Workspace] {
        [Workspace(json: ["id": "ws-nologin", "name": "No Login WS", "slug": "no-login"])]
    }
    public func fetchInitiatives(orgLogin: String, token: String) async throws -> [Initiative] { [] }
    public func fetchMilestones(orgLogin: String, initiativeId: String, token: String) async throws -> [Milestone] { [] }
    public func fetchFeatures(workspaceSlug: String, page: Int, token: String) async throws -> ([HiveFeature], PaginationInfo) { ([], .firstPageOnly) }
    public func fetchTasks(workspaceSlug: String, featureId: String, token: String) async throws -> ([WorkspaceTask], PaginationInfo) { ([], .firstPageOnly) }
}
#endif
