import SwiftUI

@main
struct GWSCLauncherApp: App {
    @StateObject private var store = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: SessionStore
    @State private var booted = false

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if !booted {
                VStack(spacing: 14) {
                    ProgressView()
                    Text("正在连接 GWSC…")
                        .font(.footnote)
                        .foregroundColor(Theme.muted)
                }
            } else if store.token != nil && store.profile != nil {
                HomeView()
            } else {
                LoginView()
            }
        }
        .task {
            if !booted {
                await store.bootstrap()
                booted = true
            }
        }
    }
}
