import Foundation
import RealityKit
import simd

enum TubeGenerator {
    static func entity(from a: SIMD3<Float>, to b: SIMD3<Float>) -> ModelEntity {
        let diff = b - a
        let dist = length(diff)
        guard dist > 0.001 else { return ModelEntity() }

        let mesh = MeshResource.generateCylinder(height: dist, radius: 0.015)
        var mat = PhysicallyBasedMaterial()
        mat.baseColor = .init(tint: .init(red: 0.2, green: 0.5, blue: 1.0, alpha: 0.5))
        mat.blending = .transparent(opacity: .init(floatLiteral: 0.4))

        let entity = ModelEntity(mesh: mesh, materials: [mat])
        entity.transform.translation = (a + b) / 2

        let dir = normalize(diff)
        entity.transform.rotation = simd_quatf(from: [0, 1, 0], to: dir)
        return entity
    }
}
