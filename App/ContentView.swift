import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            APIDemoListView()
                .tabItem { Label("API专区", systemImage: "square.grid.2x2.fill") }
            GlassDemoView()
                .tabItem { Label("液态玻璃", systemImage: "drop.fill") }
            LiveActivityDemoView()
                .tabItem { Label("灵动岛", systemImage: "capsule.fill") }
        }
    }
}
