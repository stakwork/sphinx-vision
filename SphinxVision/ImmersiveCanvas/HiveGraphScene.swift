import SwiftUI
import RealityKit

struct HiveGraphScene: View {
    var store: HiveGraphStore
    @State private var flightController = FlightController()
    @State private var rootAnchor = AnchorEntity(world: .zero)
    @State private var systemRegistered = false

    // Node opacity by layer
    private func opacity(for node: HiveNode) -> Float {
        switch node {
        case .workspace: return 1.0
        case .initiative: return 0.85
        case .milestone: return 0.70
        case .feature: return 0.55
        case .task: return 0.40
        }
    }

    var body: some View {
        RealityView { content, attachments in
            content.add(rootAnchor)

            for node in store.nodes {
                // Hit-target box
                let mesh = MeshResource.generateBox(width: 0.30, height: 0.18, depth: 0.01)
                var mat = UnlitMaterial()
                mat.color = .init(tint: .clear)
                let entity = ModelEntity(mesh: mesh, materials: [mat])
                entity.name = node.id
                entity.transform.translation = node.position
                entity.components.set(InputTargetComponent())
                entity.components.set(CollisionComponent(shapes: [
                    .generateBox(size: [0.30, 0.18, 0.01])
                ]))
                entity.components.set(OpacityComponent(opacity: opacity(for: node)))

                // Attach the SwiftUI card view
                if let attachment = attachments.entity(for: node.id) {
                    attachment.transform.translation = .zero
                    entity.addChild(attachment)
                }
                rootAnchor.addChild(entity)
            }

            // Build dependency tube edges
            let nodeMap: [String: SIMD3<Float>] = Dictionary(
                uniqueKeysWithValues: store.nodes.map { ($0.id, $0.position) }
            )
            for edge in store.edges {
                if let posA = nodeMap[edge.from], let posB = nodeMap[edge.to] {
                    let tube = TubeGenerator.entity(from: posA, to: posB)
                    rootAnchor.addChild(tube)
                }
            }

            flightController.configure(rootAnchor: rootAnchor, store: store)

        } update: { _, _ in
            // Register hover card system once
            if !systemRegistered {
                HoverCardSystem.registerSystem()
                systemRegistered = true
            }
        } attachments: {
            ForEach(store.nodes) { node in
                Attachment(id: node.id) {
                    nodeView(for: node)
                }
            }
        }
        .gesture(
            TapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    flightController.flyForward(to: value.entity)
                }
        )
        .ornament(attachmentAnchor: .scene(.bottom)) {
            Button("← Back") {
                flightController.flyBackward()
            }
            .opacity(flightController.depthHistory.isEmpty ? 0 : 1)
        }
    }

    @ViewBuilder
    private func nodeView(for node: HiveNode) -> some View {
        switch node {
        case .workspace(let ws, _):
            WorkspaceNodeView(workspace: ws)
        case .initiative(let init_, _):
            InitiativeNodeView(initiative: init_)
        case .milestone(let ms, _):
            MilestoneNodeView(milestone: ms)
        case .feature(let feat, _):
            FeatureNodeView(feature: feat)
        case .task(let task, _):
            TaskNodeView(task: task)
        }
    }
}
