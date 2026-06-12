import Foundation
import RealityKit
import Observation

@Observable
final class FlightController {
    private(set) var focusDepth: Float = LayerDepth.workspace
    private(set) var depthHistory: [Float] = []
    private(set) var rootAnchor: AnchorEntity?

    private var store: HiveGraphStore?

    func configure(rootAnchor: AnchorEntity, store: HiveGraphStore) {
        self.rootAnchor = rootAnchor
        self.store = store
    }

    func flyForward(to entity: Entity) {
        guard let rootAnchor = rootAnchor else { return }
        // Find the node by name
        let entityName = entity.name
        guard let node = store?.nodes.first(where: { $0.id == entityName }) else {
            // Fallback: try to determine depth from entity name pattern
            return
        }
        let targetZ = node.layerDepth
        let delta = targetZ - focusDepth

        var newTransform = rootAnchor.transform
        newTransform.translation.z += delta
        rootAnchor.move(to: newTransform, relativeTo: nil, duration: 0.8, timingFunction: .easeInOut)

        depthHistory.append(focusDepth)
        focusDepth = targetZ
        print("[SphinxVision] Fly → \(entityName) depth:\(targetZ)m")
    }

    func flyBackward() {
        guard let prev = depthHistory.popLast() else { return }
        guard let rootAnchor = rootAnchor else { return }

        let delta = prev - focusDepth
        var newTransform = rootAnchor.transform
        newTransform.translation.z += delta
        rootAnchor.move(to: newTransform, relativeTo: nil, duration: 0.8, timingFunction: .easeInOut)

        focusDepth = prev
        print("[SphinxVision] Fly ← back to depth:\(prev)m")
    }

    /// For testing purposes — directly set the depth without animation
    func setDepthDirectly(targetZ: Float) {
        depthHistory.append(focusDepth)
        focusDepth = targetZ
    }

    /// For testing — simulate flyBackward without RealityKit
    func flyBackwardDirect() {
        guard let prev = depthHistory.popLast() else { return }
        focusDepth = prev
    }
}
