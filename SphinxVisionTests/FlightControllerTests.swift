import XCTest
@testable import SphinxVision

/// FlightController tests exercise the depth-stack logic without RealityKit animations.
/// We use the `setDepthDirectly` / `flyBackwardDirect` test-only helpers to avoid
/// needing a live RealityKit scene.
final class FlightControllerTests: XCTestCase {

    private var controller: FlightController!

    override func setUp() {
        super.setUp()
        controller = FlightController()
    }

    // MARK: - testFlyForwardPushesDepthHistory

    func testFlyForwardPushesDepthHistory() {
        XCTAssertTrue(controller.depthHistory.isEmpty)
        XCTAssertEqual(controller.focusDepth, LayerDepth.workspace, accuracy: 0.001)

        controller.setDepthDirectly(targetZ: LayerDepth.initiative)

        XCTAssertEqual(controller.depthHistory.count, 1)
        XCTAssertEqual(controller.depthHistory.first!, LayerDepth.workspace, accuracy: 0.001)
        XCTAssertEqual(controller.focusDepth, LayerDepth.initiative, accuracy: 0.001)
    }

    // MARK: - testFlyBackwardRestoresPreviousDepth

    func testFlyBackwardRestoresPreviousDepth() {
        controller.setDepthDirectly(targetZ: LayerDepth.initiative)
        controller.setDepthDirectly(targetZ: LayerDepth.milestone)

        XCTAssertEqual(controller.focusDepth, LayerDepth.milestone, accuracy: 0.001)
        XCTAssertEqual(controller.depthHistory.count, 2)

        controller.flyBackwardDirect()

        XCTAssertEqual(controller.focusDepth, LayerDepth.initiative, accuracy: 0.001)
        XCTAssertEqual(controller.depthHistory.count, 1)
    }

    // MARK: - testFlyBackwardOnEmptyHistoryIsNoOp

    func testFlyBackwardOnEmptyHistoryIsNoOp() {
        XCTAssertTrue(controller.depthHistory.isEmpty)
        let depthBefore = controller.focusDepth

        controller.flyBackwardDirect() // should not crash

        XCTAssertEqual(controller.focusDepth, depthBefore, accuracy: 0.001, "focusDepth must be unchanged when history is empty")
        XCTAssertTrue(controller.depthHistory.isEmpty)
    }

    // MARK: - testFullDrillDownAndReturn

    func testFullDrillDownAndReturn() {
        // Fly through all 5 layers
        controller.setDepthDirectly(targetZ: LayerDepth.initiative)
        controller.setDepthDirectly(targetZ: LayerDepth.milestone)
        controller.setDepthDirectly(targetZ: LayerDepth.feature)
        controller.setDepthDirectly(targetZ: LayerDepth.task)

        XCTAssertEqual(controller.focusDepth, LayerDepth.task, accuracy: 0.001)
        XCTAssertEqual(controller.depthHistory.count, 4)

        // Fly back 4 times to reach workspace level
        controller.flyBackwardDirect()
        controller.flyBackwardDirect()
        controller.flyBackwardDirect()
        controller.flyBackwardDirect()

        XCTAssertEqual(controller.focusDepth, LayerDepth.workspace, accuracy: 0.001)
        XCTAssertTrue(controller.depthHistory.isEmpty, "depthHistory must be empty after returning to root")
    }

    // MARK: - testFocusDepthInitialValue

    func testFocusDepthInitialValue() {
        XCTAssertEqual(controller.focusDepth, LayerDepth.workspace, accuracy: 0.001,
                       "Initial focusDepth must equal LayerDepth.workspace")
    }

    // MARK: - testDepthHistoryOrderIsLIFO

    func testDepthHistoryOrderIsLIFO() {
        controller.setDepthDirectly(targetZ: LayerDepth.initiative)
        controller.setDepthDirectly(targetZ: LayerDepth.milestone)
        controller.setDepthDirectly(targetZ: LayerDepth.feature)

        // Last pushed = initiative, middle = milestone, top = feature
        controller.flyBackwardDirect()
        XCTAssertEqual(controller.focusDepth, LayerDepth.milestone, accuracy: 0.001)

        controller.flyBackwardDirect()
        XCTAssertEqual(controller.focusDepth, LayerDepth.initiative, accuracy: 0.001)

        controller.flyBackwardDirect()
        XCTAssertEqual(controller.focusDepth, LayerDepth.workspace, accuracy: 0.001)
    }
}
