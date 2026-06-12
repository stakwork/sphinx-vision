import Foundation
import RealityKit
import ARKit

class HoverCardSystem: RealityKit.System {
    static let dependencies: [SystemDependency] = []

    private let arSession = ARKitSession()
    private let worldTracking = WorldTrackingProvider()
    private var dwellTimers: [String: TimeInterval] = [:]
    private var sessionStarted = false

    required init(scene: RealityKit.Scene) {
        Task {
            do {
                try await arSession.run([worldTracking])
            } catch {
                print("[SphinxVision] HoverCardSystem: ARKit session error: \(error)")
            }
        }
    }

    func update(context: SceneUpdateContext) {
        let query = EntityQuery(where: .has(InputTargetComponent.self))
        let entities = context.scene.performQuery(query)

        // Get device anchor for gaze direction
        guard let deviceAnchor = worldTracking.queryDeviceAnchor(atTimestamp: context.deltaTime) else {
            return
        }

        let gazeTransform = deviceAnchor.originFromAnchorTransform
        let gazeOrigin = SIMD3<Float>(gazeTransform.columns.3.x,
                                      gazeTransform.columns.3.y,
                                      gazeTransform.columns.3.z)
        // Forward is -Z in device space
        let forwardCol = gazeTransform.columns.2
        let gazeDir = normalize(SIMD3<Float>(-forwardCol.x, -forwardCol.y, -forwardCol.z))

        var gazedEntityId: String? = nil

        for entity in entities {
            let entityPos = entity.position(relativeTo: nil)
            let toEntity = entityPos - gazeOrigin
            let dot = simd_dot(normalize(toEntity), gazeDir)

            // Simple cone check: dot > 0.995 means within ~5 degrees of gaze center
            if dot > 0.995 {
                let dist = length(toEntity)
                if dist < 100 { // within 100m
                    gazedEntityId = entity.name
                    break
                }
            }
        }

        for entity in entities {
            let eid = entity.name
            let isGazed = (eid == gazedEntityId)

            if isGazed {
                dwellTimers[eid, default: 0] += context.deltaTime
                if dwellTimers[eid, default: 0] >= 0.5 {
                    // Ensure hover card exists
                    if entity.findEntity(named: "hoverCard_\(eid)") == nil {
                        let hoverEntity = createHoverCard(for: entity)
                        hoverEntity.name = "hoverCard_\(eid)"
                        hoverEntity.components.set(BillboardComponent())
                        hoverEntity.transform.translation = SIMD3<Float>(0, 0.15, 0)
                        entity.addChild(hoverEntity)
                    }
                }
            } else {
                dwellTimers[eid] = 0
                if let hoverCard = entity.findEntity(named: "hoverCard_\(eid)") {
                    hoverCard.removeFromParent()
                }
            }
        }
    }

    private func createHoverCard(for entity: Entity) -> Entity {
        // Create a simple mesh-based hover card as a visual proxy
        // In a real app this would be a ViewAttachmentEntity with SwiftUI
        let mesh = MeshResource.generatePlane(width: 0.28, depth: 0.12)
        var material = UnlitMaterial()
        material.color = .init(tint: .init(white: 0.1, alpha: 0.85))
        let cardEntity = ModelEntity(mesh: mesh, materials: [material])
        return cardEntity
    }
}
