import SwiftUI
import SwiftData

@main
struct BulletApp: App {
    @State private var appState = AppState()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Page.self,
            Block.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
#if os(macOS)
                .frame(minWidth: 400, minHeight: 300)
#endif
        }
        .modelContainer(sharedModelContainer)
#if os(macOS)
        .defaultSize(width: 900, height: 600)
#endif
        
#if os(macOS)
        Settings {
            SettingsView()
                .environment(appState)
                .presentedWindowToolbarStyle(.unified(showsTitle: false))
        }
        .windowResizability(.contentSize)
#endif
    }
}
