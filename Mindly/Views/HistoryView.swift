import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: SessionStore

    private var sessions: [Session] { store.sessions.sorted { $0.date > $1.date } }

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    ContentUnavailableView("No sessions yet",
                                           systemImage: "clock",
                                           description: Text("Finished sessions and your feedback show up here."))
                } else {
                    List(sessions) { session in
                        SessionRow(session: session)
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}

private struct SessionRow: View {
    let session: Session

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.kind.systemImage)
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(session.kind.title).font(.headline)
                Text(session.date, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(Duration.seconds(session.actualDuration),
                     format: .time(pattern: .minuteSecond))
                    .monospacedDigit()
                if let feedback = session.feedback {
                    Text(String(repeating: "★", count: feedback.rating))
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }
}
