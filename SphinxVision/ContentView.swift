import SwiftUI

struct ContentView: View {
    var store: HiveGraphStore
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @State private var phase: LoadPhase = .idle

    enum LoadPhase {
        case idle
        case noToken
        case loading
        case ready
        case failed(Error)
    }

    var body: some View {
        Group {
            switch phase {
            case .idle:
                ProgressView("Checking authentication…")
                    .padding()

            case .noToken:
                VStack(spacing: 20) {
                    Image(systemName: "iphone.and.arrow.forward")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("Open Sphinx on your iPhone")
                        .font(.title)
                        .bold()
                    Text("Sign in to Hive in the Sphinx app to continue.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(40)

            case .loading:
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading Hive canvas…")
                        .foregroundColor(.secondary)
                }
                .padding()

            case .ready:
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.green)
                    Text("Opening immersive canvas…")
                        .foregroundColor(.secondary)
                }
                .padding()

            case .failed(let error):
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    Text("Failed to load Hive data")
                        .font(.title2)
                        .bold()
                    Text(error.localizedDescription)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { await loadData() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(40)
            }
        }
        .task {
            await loadData()
        }
    }

    @MainActor
    private func loadData() async {
        // Auth/IDOR: token is read exclusively from HiveTokenStore.read() here.
        // It is never accepted from URL parameters, deep links, user input, or
        // any other caller-supplied source.
        guard let token = HiveTokenStore.read() else {
            phase = .noToken
            return
        }

        phase = .loading
        await store.load(token: token)

        if let error = store.loadError {
            phase = .failed(error)
        } else if store.isReady {
            phase = .ready
            await openImmersiveSpace(id: "HiveCanvas")
        }
    }
}

#if DEBUG
#Preview {
    ContentView(store: HiveGraphStore())
}
#endif
