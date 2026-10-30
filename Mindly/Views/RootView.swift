import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ForEach(SessionKind.allCases) { kind in
                SessionView(kind: kind)
                    .tabItem { Label(kind.title, systemImage: kind.systemImage) }
            }
            HistoryView()
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
        }
    }
}

#Preview {
    RootView().environmentObject(SessionStore(filename: "preview.json"))
}
