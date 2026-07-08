import SwiftUI
import SwiftData

/// The list of pages shown inside the drawer (iOS) or the sidebar column (macOS).
/// This view owns no navigation chrome of its own — it's just content, so it can be
/// reused inside a `NavigationSplitView` sidebar or floated behind a custom drawer.
struct SidebarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Page.creationDate, order: .reverse) var pages: [Page]

    @Binding var selection: Page?

    /// Called after a page is picked, e.g. so the caller can close a drawer.
    var onSelect: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Pages")
                    .font(.headline)
                Spacer()
                Button(action: createPage) {
                    Image(systemName: "square.and.pencil")
                }
                .buttonStyle(.plain)
            }
            .padding()

            List {
                ForEach(pages) { page in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            selection = page
                        }
                        onSelect?()
                    } label: {
                        Text(page.title)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .frame(maxHeight: .infinity)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PageRowButtonStyle(isSelected: selection == page))
                    .frame(maxHeight: .infinity)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                    .listRowBackground(Color.clear)
                }
                .onDelete(perform: deletePages)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func createPage() {
        withAnimation {
            let newPage = Page(title: "Untitled")
            modelContext.insert(newPage)
            selection = newPage
            onSelect?()
        }
    }

    private func deletePages(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let pageToDelete = pages[index]
                if selection == pageToDelete {
                    selection = nil
                }
                modelContext.delete(pageToDelete)
            }
        }
    }
}

private struct PageRowButtonStyle: ButtonStyle {
    var isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                Capsule()
                    .fill(backgroundColor(isPressed: configuration.isPressed))
            )
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        if isSelected {
            return .accentColor.opacity(0.15)
        } else if isPressed {
            return .gray.opacity(0.15)
        } else {
            return .clear
        }
    }
}
