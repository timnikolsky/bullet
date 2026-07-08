import SwiftUI

@Observable @MainActor
class AppState {
    var isSidebarVisible: NavigationSplitViewVisibility = .automatic
    var currentWorkspaceID: UUID? = nil
}
