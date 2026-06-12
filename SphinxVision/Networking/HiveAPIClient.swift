import Foundation

public final class HiveAPIClient: HiveAPIClientProtocol {
    private let baseURL = "https://hive.sphinx.chat/api"
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Private helpers

    private func authorizedRequest(url: URL, token: String) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }

    private func perform(_ request: URLRequest) async throws -> Data {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw HiveAPIError.networkError(error)
        }
        guard let http = response as? HTTPURLResponse else {
            throw HiveAPIError.networkError(URLError(.badServerResponse))
        }
        switch http.statusCode {
        case 200...299:
            return data
        case 401:
            throw HiveAPIError.unauthorized
        case 404:
            throw HiveAPIError.notFound
        default:
            throw HiveAPIError.networkError(URLError(.badServerResponse))
        }
    }

    private func parseJSON(_ data: Data) throws -> Any {
        do {
            return try JSONSerialization.jsonObject(with: data)
        } catch {
            throw HiveAPIError.decodingError
        }
    }

    // MARK: - Workspace

    public func fetchWorkspaces(token: String) async throws -> [Workspace] {
        guard let url = URL(string: "\(baseURL)/workspaces") else {
            throw HiveAPIError.decodingError
        }
        let data = try await perform(authorizedRequest(url: url, token: token))
        let json = try parseJSON(data)
        if let array = json as? [[String: Any]] {
            return array.map { Workspace(json: $0) }
        } else if let dict = json as? [String: Any],
                  let array = dict["workspaces"] as? [[String: Any]] {
            return array.map { Workspace(json: $0) }
        }
        throw HiveAPIError.decodingError
    }

    // MARK: - Initiatives

    public func fetchInitiatives(orgLogin: String, token: String) async throws -> [Initiative] {
        let encoded = orgLogin.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? orgLogin
        guard let url = URL(string: "\(baseURL)/orgs/\(encoded)/initiatives") else {
            throw HiveAPIError.decodingError
        }
        let data = try await perform(authorizedRequest(url: url, token: token))
        let json = try parseJSON(data)
        if let array = json as? [[String: Any]] {
            return array.map { Initiative(json: $0) }
        } else if let dict = json as? [String: Any],
                  let array = dict["initiatives"] as? [[String: Any]] {
            return array.map { Initiative(json: $0) }
        }
        throw HiveAPIError.decodingError
    }

    // MARK: - Milestones

    public func fetchMilestones(orgLogin: String, initiativeId: String, token: String) async throws -> [Milestone] {
        let encodedOrg = orgLogin.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? orgLogin
        let encodedInit = initiativeId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? initiativeId
        guard let url = URL(string: "\(baseURL)/orgs/\(encodedOrg)/initiatives/\(encodedInit)/milestones") else {
            throw HiveAPIError.decodingError
        }
        let data = try await perform(authorizedRequest(url: url, token: token))
        let json = try parseJSON(data)
        if let array = json as? [[String: Any]] {
            return array.map { Milestone(json: $0) }
        } else if let dict = json as? [String: Any],
                  let array = dict["milestones"] as? [[String: Any]] {
            return array.map { Milestone(json: $0) }
        }
        throw HiveAPIError.decodingError
    }

    // MARK: - Features

    public func fetchFeatures(workspaceSlug: String, page: Int, token: String) async throws -> ([HiveFeature], PaginationInfo) {
        var components = URLComponents(string: "\(baseURL)/features")
        components?.queryItems = [
            URLQueryItem(name: "workspaceId", value: workspaceSlug),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "50")
        ]
        guard let url = components?.url else { throw HiveAPIError.decodingError }
        let data = try await perform(authorizedRequest(url: url, token: token))
        let json = try parseJSON(data)
        if let dict = json as? [String: Any] {
            let featuresArray = dict["features"] as? [[String: Any]] ?? dict["data"] as? [[String: Any]] ?? []
            let features = featuresArray.map { HiveFeature(json: $0) }
            let pagination = PaginationInfo(json: dict)
            return (features, pagination)
        } else if let array = json as? [[String: Any]] {
            return (array.map { HiveFeature(json: $0) }, .firstPageOnly)
        }
        throw HiveAPIError.decodingError
    }

    // MARK: - Tasks

    public func fetchTasks(workspaceSlug: String, featureId: String, token: String) async throws -> ([WorkspaceTask], PaginationInfo) {
        var components = URLComponents(string: "\(baseURL)/tasks")
        components?.queryItems = [
            URLQueryItem(name: "workspaceId", value: workspaceSlug),
            URLQueryItem(name: "featureId", value: featureId),
            URLQueryItem(name: "limit", value: "50")
        ]
        guard let url = components?.url else { throw HiveAPIError.decodingError }
        let data = try await perform(authorizedRequest(url: url, token: token))
        let json = try parseJSON(data)
        if let dict = json as? [String: Any] {
            let tasksArray = dict["tasks"] as? [[String: Any]] ?? dict["data"] as? [[String: Any]] ?? []
            let tasks = tasksArray.map { WorkspaceTask(json: $0) }
            let pagination = PaginationInfo(json: dict)
            return (tasks, pagination)
        } else if let array = json as? [[String: Any]] {
            return (array.map { WorkspaceTask(json: $0) }, .firstPageOnly)
        }
        throw HiveAPIError.decodingError
    }
}
