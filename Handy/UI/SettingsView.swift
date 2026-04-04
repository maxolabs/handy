import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            GestureGuideView()
                .tabItem {
                    Label("Gestures", systemImage: "hand.raised")
                }
        }
        .frame(minWidth: 300, minHeight: 350)
    }
}
