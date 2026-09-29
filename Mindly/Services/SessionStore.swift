import Foundation

/// Stores sessions as JSON in the app's Documents folder. Everything stays on the device.
final class SessionStore: ObservableObject {
    @Published private(set) var sessions: [Session] = []

    private let fileURL: URL

    init(filename: String = "sessions.json") {
        fileURL = URL.documentsDirectory.appending(path: filename)
        load()
    }

    func add(_ session: Session) {
        sessions.append(session)
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        sessions = (try? JSONDecoder().decode([Session].self, from: data)) ?? []
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(sessions)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
        } catch {
            print("Mindly: failed to save sessions: \(error)")
        }
    }
}
