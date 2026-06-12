import XCTest
@testable import SphinxVision

// MARK: - URLProtocol Stub

final class StubURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = StubURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
    override func stopLoading() {}
}

// MARK: - Tests

final class HiveAPIClientTests: XCTestCase {

    private var client: HiveAPIClient!
    private var session: URLSession!

    override func setUp() {
        super.setUp()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        session = URLSession(configuration: config)
        client = HiveAPIClient(session: session)
    }

    override func tearDown() {
        StubURLProtocol.requestHandler = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func fixture(named name: String) -> Data {
        let bundle = Bundle(for: HiveAPIClientTests.self)
        if let url = bundle.url(forResource: name, withExtension: "json") {
            return (try? Data(contentsOf: url)) ?? Data()
        }
        // Fallback: load from relative path
        let path = "\(Bundle(for: HiveAPIClientTests.self).bundlePath)/../Fixtures/\(name).json"
        return (try? Data(contentsOf: URL(fileURLWithPath: path))) ?? Data()
    }

    private func stubResponse(statusCode: Int, data: Data, url: URL = URL(string: "https://hive.sphinx.chat/api/workspaces")!) -> HTTPURLResponse {
        HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
    }

    // MARK: - testWorkspaceWithOrgLogin

    func testWorkspaceWithOrgLogin() async throws {
        let data = fixture(named: "workspace_with_orglogin")
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        let workspaces = try await client.fetchWorkspaces(token: "test-token")
        XCTAssertFalse(workspaces.isEmpty)
        XCTAssertEqual(workspaces.first?.orgLogin, "acme")
    }

    // MARK: - testWorkspaceWithoutOrgLogin

    func testWorkspaceWithoutOrgLogin() async throws {
        let data = fixture(named: "workspace_without_orglogin")
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        let workspaces = try await client.fetchWorkspaces(token: "test-token")
        XCTAssertFalse(workspaces.isEmpty)
        XCTAssertNil(workspaces.first?.orgLogin, "workspace without orgLogin key should have nil orgLogin")
    }

    // MARK: - testFetchInitiativesParsesCount

    func testFetchInitiativesParsesCount() async throws {
        let data = fixture(named: "initiatives")
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        let initiatives = try await client.fetchInitiatives(orgLogin: "acme", token: "test-token")
        XCTAssertEqual(initiatives.count, 3)
    }

    // MARK: - testFetchMilestonesHasInitiativeIdFK

    func testFetchMilestonesHasInitiativeIdFK() async throws {
        let data = fixture(named: "milestones")
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
        let milestones = try await client.fetchMilestones(orgLogin: "acme", initiativeId: "init-001", token: "test-token")
        XCTAssertFalse(milestones.isEmpty)
        for ms in milestones {
            XCTAssertFalse(ms.initiativeId.isEmpty, "Every milestone must have a non-empty initiativeId")
        }
    }

    // MARK: - test401ThrowsUnauthorized

    func test401ThrowsUnauthorized() async {
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil)!
            return (response, Data())
        }
        do {
            _ = try await client.fetchWorkspaces(token: "bad-token")
            XCTFail("Expected HiveAPIError.unauthorized to be thrown")
        } catch HiveAPIError.unauthorized {
            // expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - testMalformedJSONThrowsDecodingError

    func testMalformedJSONThrowsDecodingError() async {
        let badData = "not json at all { broken".data(using: .utf8)!
        StubURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, badData)
        }
        do {
            _ = try await client.fetchWorkspaces(token: "test-token")
            XCTFail("Expected HiveAPIError.decodingError to be thrown")
        } catch HiveAPIError.decodingError {
            // expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
