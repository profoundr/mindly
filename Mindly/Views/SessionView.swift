import SwiftUI
import UIKit

struct SessionView: View {
    let kind: SessionKind

    @EnvironmentObject private var store: SessionStore
    @StateObject private var timer = TimerEngine()
    @State private var recommendation: Recommendation?
    @State private var completed: Session?
    @State private var showFeedback = false

    private let coach: SessionCoach = HeuristicCoach()

    private var isActive: Bool { timer.state == .running || timer.state == .paused }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    ProgressRing(progress: timer.progress)
                    if kind == .breathing, isActive, let pattern = recommendation?.breathPattern {
                        BreathingGuide(pattern: pattern, elapsed: timer.elapsed)
                    }
                    Text(format(timer.state == .idle ? (recommendation?.duration ?? kind.defaultDuration) : timer.remaining))
                        .font(.system(size: 52, weight: .light, design: .rounded))
                        .monospacedDigit()
                }
                .frame(width: 260, height: 260)

                if kind == .breathing, isActive, let pattern = recommendation?.breathPattern {
                    Text(pattern.phase(at: timer.elapsed).phase.label)
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.secondary)
                } else if timer.state == .idle, let recommendation {
                    VStack(spacing: 6) {
                        Text(recommendation.reason)
                        if kind == .breathing {
                            Text("Pattern \(recommendation.breathPattern.summary) seconds")
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                }

                controls

                Spacer()
            }
            .navigationTitle(kind.title)
            .onAppear(perform: refreshRecommendation)
            .onChange(of: timer.state) { _, newState in
                if newState == .finished { finishSession() }
            }
            .sheet(isPresented: $showFeedback, onDismiss: saveCompleted) {
                FeedbackSheet { feedback in
                    completed?.feedback = feedback
                    showFeedback = false
                }
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        switch timer.state {
        case .idle:
            Button("Start") {
                timer.start(duration: recommendation?.duration ?? kind.defaultDuration)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        case .running, .paused:
            HStack(spacing: 16) {
                if timer.state == .running {
                    Button("Pause") { timer.pause() }
                } else {
                    Button("Resume") { timer.resume() }
                }
                Button("End", role: .destructive) { timer.stop() }
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        case .finished:
            EmptyView()
        }
    }

    private func refreshRecommendation() {
        guard timer.state == .idle else { return }
        recommendation = coach.recommendation(for: kind, history: store.sessions)
    }

    private func finishSession() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        completed = Session(
            kind: kind,
            date: Date(),
            plannedDuration: timer.duration,
            actualDuration: timer.elapsed,
            breathPattern: kind == .breathing ? recommendation?.breathPattern : nil
        )
        showFeedback = true
    }

    /// Runs whenever the feedback sheet closes, whether feedback was given or skipped.
    private func saveCompleted() {
        if let completed { store.add(completed) }
        completed = nil
        timer.reset()
        refreshRecommendation()
    }

    private func format(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded(.up))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

struct ProgressRing: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.quaternary, lineWidth: 10)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: progress)
        }
    }
}

struct BreathingGuide: View {
    let pattern: BreathPattern
    let elapsed: TimeInterval

    var body: some View {
        Circle()
            .fill(Color.accentColor.opacity(0.15))
            .scaleEffect(scale)
            .padding(20)
            .animation(.linear(duration: 0.1), value: scale)
    }

    private var scale: Double {
        let (phase, fraction) = pattern.phase(at: elapsed)
        switch phase {
        case .inhale: return 0.5 + 0.5 * fraction
        case .holdIn: return 1
        case .exhale: return 1 - 0.5 * fraction
        case .holdOut: return 0.5
        }
    }
}

#Preview {
    SessionView(kind: .breathing).environmentObject(SessionStore(filename: "preview.json"))
}
