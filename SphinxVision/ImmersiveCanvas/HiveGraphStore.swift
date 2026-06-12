import Foundation
import Observation

@Observable
final class HiveGraphStore {
    var nodes: [HiveNode] = []
    var edges: [(from: String, to: String)] = []
    var isReady = false
    var loadError: Error?

    func load(token: String, client: HiveAPIClientProtocol = HiveAPIClient()) async {
        isReady = false
        loadError = nil
        nodes = []
        edges = []

        do {
            // Phase 1: Workspaces
            let workspaces = try await client.fetchWorkspaces(token: token)
            print("[SphinxVision] Loaded \(workspaces.count) workspaces")

            // Phase 2: Initiatives — concurrent per workspace
            var allInitiatives: [Initiative] = []
            try await withThrowingTaskGroup(of: [Initiative].self) { group in
                for workspace in workspaces {
                    guard let orgLogin = workspace.orgLogin else {
                        print("[SphinxVision] WARNING: workspace \(workspace.id) has no orgLogin — skipping initiative fetch")
                        return
                    }
                    group.addTask {
                        try await client.fetchInitiatives(orgLogin: orgLogin, token: token)
                    }
                }
                for try await initiatives in group {
                    allInitiatives.append(contentsOf: initiatives)
                }
            }
            print("[SphinxVision] Loaded \(allInitiatives.count) initiatives")

            // Phase 3: Milestones — concurrent per initiative
            // Build orgLogin map for lookups
            var workspaceOrgMap: [String: String] = [:]
            for ws in workspaces {
                if let orgLogin = ws.orgLogin {
                    workspaceOrgMap[ws.id] = orgLogin
                }
            }

            var allMilestones: [Milestone] = []
            try await withThrowingTaskGroup(of: [Milestone].self) { group in
                for initiative in allInitiatives {
                    // find the orgLogin for this initiative's workspace
                    let orgLogin: String
                    if let wsId = initiative.workspaceId, let login = workspaceOrgMap[wsId] {
                        orgLogin = login
                    } else if let firstOrg = workspaceOrgMap.values.first {
                        orgLogin = firstOrg
                    } else {
                        return
                    }
                    let initId = initiative.id
                    group.addTask {
                        try await client.fetchMilestones(orgLogin: orgLogin, initiativeId: initId, token: token)
                    }
                }
                for try await milestones in group {
                    allMilestones.append(contentsOf: milestones)
                }
            }
            print("[SphinxVision] Loaded \(allMilestones.count) milestones")

            // Phase 4: Features — paginated per workspace
            var allFeatures: [HiveFeature] = []
            for workspace in workspaces {
                guard let slug = workspace.slug else { continue }
                var page = 1
                while true {
                    let (features, pagination) = try await client.fetchFeatures(workspaceSlug: slug, page: page, token: token)
                    allFeatures.append(contentsOf: features)
                    if !pagination.hasMore { break }
                    page += 1
                }
            }
            print("[SphinxVision] Loaded \(allFeatures.count) features")

            // Phase 5: Tasks — concurrent per feature, build edges
            var allTasks: [WorkspaceTask] = []
            var taskEdges: [(from: String, to: String)] = []
            try await withThrowingTaskGroup(of: ([WorkspaceTask], [(String, String)]).self) { group in
                for feature in allFeatures {
                    guard let slug = workspaces.first(where: { $0.id == feature.workspaceId })?.slug
                            ?? workspaces.first?.slug
                    else { continue }
                    let featureId = feature.id
                    group.addTask {
                        let (tasks, _) = try await client.fetchTasks(workspaceSlug: slug, featureId: featureId, token: token)
                        var localEdges: [(String, String)] = []
                        for task in tasks {
                            for depId in task.dependsOnTaskIds {
                                localEdges.append((task.id, depId))
                            }
                        }
                        return (tasks, localEdges)
                    }
                }
                for try await (tasks, localEdges) in group {
                    allTasks.append(contentsOf: tasks)
                    taskEdges.append(contentsOf: localEdges)
                }
            }
            print("[SphinxVision] Loaded \(allTasks.count) tasks")
            print("[SphinxVision] Resolved \(taskEdges.count) dependency edges")

            // Phase 6: Layout nodes in 3D space
            let layoutedNodes = layoutNodes(
                workspaces: workspaces,
                initiatives: allInitiatives,
                milestones: allMilestones,
                features: allFeatures,
                tasks: allTasks
            )

            nodes = layoutedNodes
            edges = taskEdges
            isReady = true

        } catch {
            loadError = error
            isReady = false
            print("[SphinxVision] Load failed: \(error)")
        }
    }

    // MARK: - Layout

    private func layoutNodes(
        workspaces: [Workspace],
        initiatives: [Initiative],
        milestones: [Milestone],
        features: [HiveFeature],
        tasks: [WorkspaceTask]
    ) -> [HiveNode] {
        var result: [HiveNode] = []

        func position(for items: [Any], index: Int, z: Float) -> SIMD3<Float> {
            let count = items.count
            let xSpacing: Float = 1.5
            let ySpacing: Float = 1.2
            let cols = max(1, Int(ceil(sqrt(Double(count)))))
            let col = index % cols
            let row = index / cols
            let totalWidth = Float(cols - 1) * xSpacing
            let totalHeight = Float((count / cols)) * ySpacing
            let x = Float(col) * xSpacing - totalWidth / 2
            let y = -(Float(row) * ySpacing - totalHeight / 2)
            return SIMD3<Float>(x, y, z)
        }

        for (i, ws) in workspaces.enumerated() {
            result.append(.workspace(ws, position: position(for: workspaces, index: i, z: LayerDepth.workspace)))
        }
        for (i, init_) in initiatives.enumerated() {
            result.append(.initiative(init_, position: position(for: initiatives, index: i, z: LayerDepth.initiative)))
        }
        for (i, ms) in milestones.enumerated() {
            result.append(.milestone(ms, position: position(for: milestones, index: i, z: LayerDepth.milestone)))
        }
        for (i, feat) in features.enumerated() {
            result.append(.feature(feat, position: position(for: features, index: i, z: LayerDepth.feature)))
        }
        for (i, task) in tasks.enumerated() {
            result.append(.task(task, position: position(for: tasks, index: i, z: LayerDepth.task)))
        }

        return result
    }
}
