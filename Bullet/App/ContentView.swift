import SwiftUI
import SwiftData
#if os(iOS)
import UIKit
#endif

struct ContentView: View {
    @State private var settingsOpen = false
    @State private var selectedPage: Page?

#if os(iOS)
    @State private var isSidebarOpen = false
    @State private var dragTranslation: CGFloat = 0
    @State private var isDraggingSidebar = false
    private let sidebarWidth: CGFloat = 300
#endif

    var body: some View {
#if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            splitViewBody
        } else {
            iPhoneBody
        }
#else
        splitViewBody
#endif
    }

    private var splitViewBody: some View {
        NavigationSplitView {
            SidebarView(selection: $selectedPage)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220)
                .toolbar {
                    ToolbarItem {
                        Button {
                            settingsOpen.toggle()
                        } label: {
                            Label("Settings", systemImage: "gearshape")
                        }
                    }
                }
                .navigationDestination(isPresented: $settingsOpen) {
                    SettingsView()
                }
        } detail: {
            Group {
                if let selectedPage {
                    PageView(page: selectedPage)
                        .id(selectedPage.id)
                        .transition(.opacity)
                } else {
                    Text("Select a page to start writing.")
                        .foregroundStyle(.secondary)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: selectedPage)
        }
    }

#if os(iOS)
    private var iPhoneBody: some View {
        ZStack(alignment: .leading) {
            Color(uiColor: .secondarySystemBackground)
                .ignoresSafeArea()

            SidebarView(
                selection: $selectedPage,
                onSelect: { closeSidebar() }
            )
            .frame(width: sidebarWidth)

            mainContent
                .clipShape(RoundedRectangle(cornerRadius: mainContentCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: mainContentCornerRadius, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.25 * revealProgress), radius: 20, x: -4, y: 0)
                .scaleEffect(mainContentScale, anchor: .leading)
                .offset(x: mainContentOffset)
                .ignoresSafeArea()
                .disabled(isSidebarOpen)
                .simultaneousGesture(sidebarDragGesture(), isEnabled: !isSidebarOpen)

            if isSidebarOpen {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .padding(.leading, sidebarWidth)
                    .onTapGesture { closeSidebar() }
            }
        }
    }

    private var mainContentOffset: CGFloat {
        (isSidebarOpen ? sidebarWidth : 0) + dragTranslation
    }

    /// How far open the sidebar is, from 0 (closed) to 1 (fully open) — tracks the
    /// drag continuously rather than snapping once the sidebar is toggled.
    private var revealProgress: CGFloat {
        mainContentOffset / sidebarWidth
    }

    private var mainContentScale: CGFloat {
        1 - 0.03 * revealProgress
    }

    /// UIScreen exposes no public API for the device's actual corner radius, so this
    /// approximates the rounded-rect look modern iPhones use (roughly matches iPhone
    /// 14/15/16-class devices). Jumps straight to full radius rather than tracking
    /// `revealProgress` — animated via `withAnimation` on toggle/settle, but snaps
    /// instantly (matching the finger) during an active drag.
    private var mainContentCornerRadius: CGFloat {
        mainContentOffset > 0 ? 44 : 0
    }

    private var mainContent: some View {
        NavigationStack {
            Group {
                if let selectedPage {
                    PageView(page: selectedPage)
                        .id(selectedPage.id)
                        .transition(.opacity)
                } else {
                    Text("Select a page to start writing.")
                        .foregroundStyle(.secondary)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: selectedPage)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .scrollDisabled(isDraggingSidebar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.snappy) { isSidebarOpen.toggle() }
                    } label: {
                        Label("Menu", systemImage: "list.bullet")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        settingsOpen.toggle()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .navigationDestination(isPresented: $settingsOpen) {
                SettingsView()
            }
        }
    }

    private func closeSidebar() {
        withAnimation(.snappy) { isSidebarOpen = false }
    }

    private func isWithinHorizontalCone(_ translation: CGSize) -> Bool {
        abs(translation.width) >= abs(translation.height)
    }

    /// Lets the user drag the main content to interactively open/close the sidebar,
    /// mirroring the Claude/ChatGPT-style drawer.
    private func sidebarDragGesture() -> some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .local)
            .onChanged { value in
                // Only treat this as a sidebar swipe within a ±45° cone of horizontal —
                // a translation whose horizontal component is at least as large as its
                // vertical one. Otherwise leave it alone so vertical scrolling isn't
                // hijacked by a swipe that merely has a slight sideways tilt.
                guard isWithinHorizontalCone(value.translation) else { return }
                isDraggingSidebar = true
                let base: CGFloat = isSidebarOpen ? sidebarWidth : 0
                let proposed = base + value.translation.width
                dragTranslation = min(max(proposed, 0), sidebarWidth) - base
            }
            .onEnded { value in
                isDraggingSidebar = false
                guard isWithinHorizontalCone(value.translation) else {
                    withAnimation(.snappy) { dragTranslation = 0 }
                    return
                }
                let base: CGFloat = isSidebarOpen ? sidebarWidth : 0
                let projected = base + value.predictedEndTranslation.width
                withAnimation(.snappy) {
                    isSidebarOpen = projected > sidebarWidth / 2
                    dragTranslation = 0
                }
            }
    }
#endif
}
