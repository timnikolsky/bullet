
import SwiftUI

struct SettingsView: View {
    @AppStorage("authorName") private var authorName: String = "User"
    @State private var selection: SettingsTab = .general
    
    enum SettingsTab: Hashable {
        case general, appearance, sync
    }
    
    var body: some View {
        TabView(selection: $selection) {
            VStack {
                Form {
                    Section("Profile") {
                        TextField("Author Name", text: $authorName)
                    }
                    
                    Section("About") {
                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle("Settings")
            }
            .tabItem {
                Label("General", systemImage: "gearshape")
            }
            .tag(SettingsTab.general)
            
            VStack {
                Text("Appearance")
            }
            .tabItem {
                Label("Appearance", systemImage: "eye")
            }
            .tag(SettingsTab.appearance)
            
            VStack {
                Text("Sync")
            }
            .tabItem {
                Label("Sync", systemImage: "arrow.2.circlepath.circle")
            }
            .tag(SettingsTab.sync)
        }
        .tabViewStyle(.sidebarAdaptable)
        //        Form {
        //            Section("Profile") {
        //                TextField("Author Name", text: $authorName)
        //            }
        //
        //            Section("About") {
        //                HStack {
        //                    Text("Version")
        //                    Spacer()
        //                    Text("1.0.0")
        //                        .foregroundStyle(.secondary)
        //                }
        //            }
        //        }
        //        .navigationTitle("Settings")
        //        #if os(macOS)
        //        .frame(width: 400, height: 300)
        //        .padding(20)
        //        #endif
    }
}
