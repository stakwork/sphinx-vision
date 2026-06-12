import XCTest
@testable import SphinxVision

final class HiveGraphStoreTests: XCTestCase {

    // MARK: - testZDepthAssignment

    func testZDepthAssignment() async throws {
        let store = HiveGraphStore()
        let client = MockHiveAPIClient()
        await store.load(token: "test", client: client)

        XCTAssertTrue(store.isReady)

        let workspaceNodes = store.nodes.filter { if case .workspace = $0 { return true }; return false }
        let initiativeNodes = store.nodes.filter { if case .initiative = $0 { return true }; return false }
        let milestoneNodes = store.nodes.filter { if case .milestone = $0 { return true }; return false }
        let featureNodes = store.nodes.filter { if case .feature = $0 { return true }; return false }
        let taskNodes = store.nodes.filter { if case .task = $0 { return true }; return false }

        XCTAssertFalse(workspaceNodes.isEmpty)
        XCTAssertFalse(initiativeNodes.isEmpty)
        XCTAssertFalse(milestoneNodes.isEmpty)
        XCTAssertFalse(featureNodes.isEmpty)
        XCTAssertFalse(taskNodes.isEmpty)

        for node in workspaceNodes {
            XCTAssertEqual(node.position.z, LayerDepth.workspace, accuracy: 0.001)
        }
        for node in initiativeNodes {
            XCTAssertEqual(node.position.z, LayerDepth.initiative, accuracy: 0.001)
        }
        for node in milestoneNodes {
            XCTAssertEqual(node.position.z, LayerDepth.milestone, accuracy: 0.001)
        }
        for node in featureNodes {
            XCTAssertEqual(node.position.z, LayerDepth.feature, accuracy: 0.001)
        }
        for node in taskNodes {
            XCTAssertEqual(node.position.z, LayerDepth.task, accuracy: 0.001)
        }
    }

    // MARK: - testDependencyEdgesResolved

    func testDependencyEdgesResolved() async throws {
        let store = HiveGraphStore()
        let client = MockHiveAPIClient()
        await store.load(token: "test", client: client)

        XCTAssertTrue(store.isReady)
        // MockHiveAPIClient creates task-3 in each feature with dependsOnTaskIds = [task-1]
        // so we expect at least one edge per feature
        XCTAssertFalse(store.edges.isEmpty, "Dependency edges should be non-empty with mock data")

        // Verify edge structure: both from and to should be real task IDs
        let taskIds = Set(store.nodes.compactMap { node -> String? in
            if case .task(let t, _) = node { return t.id }
            return nil
        })
        for edge in store.edges {
            XCTAssertTrue(taskIds.contains(edge.from), "Edge 'from' ID \(edge.from) must be a known task")
            XCTAssertTrue(taskIds.contains(edge.to), "Edge 'to' ID \(edge.to) must be a known task")
        }
    }

    // MARK: - testNilOrgLoginProducesNoInitiatives

    func testNilOrgLoginProducesNoInitiatives() async throws {
        let store = HiveGraphStore()
        let client = NilOrgLoginMockHiveAPIClient()
        await store.load(token: "test", client: client)

        // Should not crash and should produce zero initiative nodes
        let initiativeNodes = store.nodes.filter {
            if case .initiative = $0 { return true }; return false
        }
        XCTAssertEqual(initiativeNodes.count, 0, "No initiatives expected when orgLogin is nil")
        // isReady should still be true — workspace was found but silently skipped
        XCTAssertTrue(store.isReady)
    }

    // MARK: - testIsReadyAfterLoad

    func testIsReadyAfterLoad() async throws {
        let store = HiveGraphStore()
        XCTAssertFalse(store.isReady, "isReady must be false before load")

        let client = MockHiveAPIClient()
        await store.load(token: "test", client: client)

        XCTAssertTrue(store.isReady, "isReady must be true after successful load")
        XCTAssertNil(store.loadError)
    }

    // MARK: - testLoadErrorOnFailure

    func testLoadErrorOnFailure() async throws {
        let store = HiveGraphStore()
        let client = FailingMockHiveAPIClient()
        await store.load(token: "test", client: client)

        XCTAssertFalse(store.isReady, "isReady must be false after a failed load")
        XCTAssertNotNil(store.loadError, "loadError must be set after failure")
    }
}
