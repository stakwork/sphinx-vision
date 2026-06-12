import SwiftUI

@main
struct SphinxVisionApp: App {
    @State private var store = HiveGraphStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }

        ImmersiveSpace(id: "HiveCanvas") {
            HiveGraphScene(store: store)
        }
        .immersionStyle(selection: .constant(.full), in: .full)
    }
}
