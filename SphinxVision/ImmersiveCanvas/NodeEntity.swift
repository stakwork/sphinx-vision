import Foundation
import simd

public enum HiveNode: Identifiable {
    case workspace(Workspace, position: SIMD3<Float>)
    case initiative(Initiative, position: SIMD3<Float>)
    case milestone(Milestone, position: SIMD3<Float>)
    case feature(HiveFeature, position: SIMD3<Float>)
    case task(WorkspaceTask, position: SIMD3<Float>)

    public var id: String {
        switch self {
        case .workspace(let w, _): return w.id
        case .initiative(let i, _): return i.id
        case .milestone(let m, _): return m.id
        case .feature(let f, _): return f.id
        case .task(let t, _): return t.id
        }
    }

    public var position: SIMD3<Float> {
        switch self {
        case .workspace(_, let pos): return pos
        case .initiative(_, let pos): return pos
        case .milestone(_, let pos): return pos
        case .feature(_, let pos): return pos
        case .task(_, let pos): return pos
        }
    }

    public var layerName: String {
        switch self {
        case .workspace: return "workspace"
        case .initiative: return "initiative"
        case .milestone: return "milestone"
        case .feature: return "feature"
        case .task: return "task"
        }
    }

    public var layerDepth: Float {
        switch self {
        case .workspace: return LayerDepth.workspace
        case .initiative: return LayerDepth.initiative
        case .milestone: return LayerDepth.milestone
        case .feature: return LayerDepth.feature
        case .task: return LayerDepth.task
        }
    }
}

public enum LayerDepth {
    public static let workspace:  Float = -10
    public static let initiative: Float = -25
    public static let milestone:  Float = -40
    public static let feature:    Float = -55
    public static let task:       Float = -70
}
