import SwiftUI

struct RootView: View {
    @Environment(SessionStore.self) private var sessionStore
    @Environment(GraphStore.self) private var graphStore

    var body: some View {
        ZStack {
            MeshBackgroundView()

            TabView {
                GraphHomeView()
                    .tabItem {
                        Label("Graph", systemImage: "point.3.connected.trianglepath.dotted")
                    }

                ConnectionsView()
                    .tabItem {
                        Label("Connections", systemImage: "person.2.wave.2")
                    }
            }
            .tint(Theme.accent)
            .fontDesign(.rounded)
            .toolbarBackground(.ultraThinMaterial, for: .tabBar)
            .toolbarBackgroundVisibility(.visible, for: .tabBar)
        }
        .overlay(alignment: .topLeading) {
            if sessionStore.isDemoMode {
                Label("Demo Mode", systemImage: "sparkles")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(Theme.border, lineWidth: 0.8)
                            .allowsHitTesting(false)
                    }
                    .padding(.top, 10)
                    .padding(.leading, 14)
            }
        }
        .overlay(alignment: .topTrailing) {
            if sessionStore.bootstrapState == .ready {
                Button {
                    Task {
                        await graphStore.stopLive()
                        await sessionStore.signOut()
                    }
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(11)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay {
                            Circle()
                                .stroke(Theme.border, lineWidth: 0.8)
                                .allowsHitTesting(false)
                        }
                }
                .padding(.top, 8)
                .padding(.trailing, 16)
            }
        }
    }
}
