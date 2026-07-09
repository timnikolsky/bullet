import SwiftData
import SwiftUI

//extension UIKeyboardType {
//  static let emoji = UIKeyboardType(rawValue: 124)
//}
//
//struct UITextFieldWrapper: UIViewRepresentable {
//  @Binding var text: String
//  @Binding var textField: UITextField?
//
//  func makeUIView(context: Context) -> UITextField {
//    let tf = UITextField()
//    tf.keyboardType = .emoji!  // ⚠️ private API
//    tf.delegate = context.coordinator
//    tf.autocorrectionType = .no
//    tf.autocapitalizationType = .none
//    tf.isHidden = true
//    DispatchQueue.main.async {
//      self.textField = tf
//    }
//    return tf
//  }
//
//  func updateUIView(_ uiView: UITextField, context: Context) {
//    uiView.text = text
//  }
//
//  func makeCoordinator() -> Coordinator {
//    Coordinator(text: $text)
//  }
//
//  class Coordinator: NSObject, UITextFieldDelegate {
//    @Binding var text: String
//
//    init(text: Binding<String>) {
//      _text = text
//    }
//
//    func textField(
//      _ textField: UITextField, shouldChangeCharactersIn range: NSRange,
//      replacementString string: String
//    ) -> Bool {
//      // Only allow one emoji
//      if string.isEmpty { return true }  // allow backspace
//      text = string
//      textField.resignFirstResponder()  // close keyboard immediately
//      return false
//    }
//  }
//}

enum EditorFocus: Hashable {
    case title
    case block(UUID)
}

struct PageView: View {
    @State var title = "My Home"
    @State var scrollViewId = UUID()
    @State private var hasCover = true
    @State var hasIcon = true
    @State var showingEmojiField = false
    @State var showingIconPicker = false
    @State var showingPageDeletionConfirmation = false
    @State private var showingPageMenu = false
#if os(iOS)
    @State private var blockSelections: [UUID: NSRange] = [:]
#else
    @State private var blockSelections: [UUID: TextSelection] = [:]
#endif
    @State private var pendingFocusBlockId: UUID? = nil
    
    @Bindable var page: Page
    @Environment(\.modelContext) private var modelContext
    @FocusState private var focusedItem: EditorFocus?
    
    var rootBlocks: [Block] {
        let allBlocks = page.blocks
        return allBlocks
            .filter { $0.parent == nil }
            .sorted { $0.order < $1.order }
    }
    
    var sortedBlocks: [Block] {
        rootBlocks.sorted(by: { $0.order < $1.order })
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                //          EmojiInputField(text: $page.icon)
                Button {
                    showingIconPicker = true
                } label: {
                    PageIcon(icon: page.icon, iconType: page.iconType)
                }
                TextField("Title", text: $page.title)
                    .font(.system(.largeTitle, design: .serif))
                    .focused($focusedItem, equals: .title)
                    .multilineTextAlignment(.leading)
                
                VStack {
                    ForEach(sortedBlocks) { block in
                        BlockView(
                            block: block,
                            focusedItem: $focusedItem,
                            selection: selectionBinding(for: block),
                            pendingFocusId: $pendingFocusBlockId,
                            onSplit: { currentBlock, trailingText in
                                splitBlock(after: currentBlock, withText: trailingText)
                            },
                            onBackspaceAtStart: { currentBlock in
                                handleBackspaceAtStart(for: currentBlock)
                            },
                            
                        )
                    }
                }
                .padding(8)
                
                Color.orange
                    .contentShape(Rectangle())
                    .frame(minHeight: 200)
                    .onTapGesture {
                        createNewBlockAtEnd()
                    }
            }
        }
        .onChange(of: focusedItem) { oldFocus, newFocus in
            handleFocusChange(from: oldFocus, to: newFocus)
        }
        
        .safeAreaInset(edge: .bottom) {
            if isAnyBlockFocused {
                //                EditorToolbarView()
            }
        }
        
        .sheet(isPresented: $showingIconPicker) {
            IconPicker(icon: $page.icon, iconType: $page.iconType)
        }
        //    ScrollView {
        //      VStack(alignment: .center, spacing: 0) {
        //        if hasCover {
        ////          Image("Lake")
        ////            .resizable()
        ////            .aspectRatio(contentMode: .fill)
        ////            .frame(height: 240)
        ////            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        ////            .clipped()
        ////            .modifier { content in
        ////              if #available(iOS 26, macOS 26, *) {
        ////                content.backgroundExtensionEffect()
        ////              } else {
        ////                content
        ////              }
        ////            }
        //        }
        //
        //        VStack {
        //          VStack(alignment: .leading) {
        //            if hasIcon {
        ////              EmojiButton(emoji: $page.icon ?? "🏠")
        //            }
        //
        //            TextField("Title", text: $page.title).font(.system(.largeTitle, design: .serif))
        //              .multilineTextAlignment(.leading)
        //              .focused($titleIsFocused)
        //          }
        //          .frame(maxWidth: .infinity, alignment: .leading)
        //
        //          VStack(alignment: .leading) {
        //            Text(
        //              String(
        //                repeating:
        //                  "Lorem ipsum dolor sit amet ",
        //                count: 1
        //              )
        //            )
        //            .frame(maxWidth: .infinity, alignment: .leading)
        //          }
        //        }
        //        .padding()
        //        .frame(maxWidth: 640)
        //
        //      }
        //      .frame(
        //        minWidth: 0,
        //        maxWidth: .infinity,
        //        minHeight: 0,
        //        maxHeight: .infinity,
        //        alignment: .topLeading
        //      )
        //    }
        //    .id(scrollViewId)
        //    .sheet(isPresented: $showingPageMenu) {
        //        NavigationStack { // NavigationStack allows for sub-menus if needed
        //            List {
        //                Section {
        //                    Button {
        //                        withAnimation {
        //                          hasCover.toggle()
        //                        }
        //                    } label: {
        //                        Label(hasCover ? "Remove Cover" : "Add Cover", systemImage: "photo")
        //                    }
        //                }
        //            }
        //        }
        //            .presentationDetents([.medium, .large]) // Allows a half-height sheet like Notion
        //            .presentationDragIndicator(.visible)   // Adds the little grabber bar at the top
        //    }
        //    .toolbar {
        ////      ToolbarItem(placement: .principal) {
        ////        Button {
        ////            showingPageMenu = true
        ////        } label: {
        ////          HStack(spacing: 6) {
        ////            if page.icon != nil {
        ////              Text(page.icon!)
        ////            }
        ////            Text(page.title)
        ////              .font(.headline)
        ////          }
        ////        }
        ////        .padding()
        ////        .frame(height: 44)
        ////        .modifier { content in
        ////          if #available(iOS 26, macOS 26, *) {
        ////            content.glassEffect(.regular.interactive())
        ////          } else {
        ////            content
        ////          }
        ////        }
        //      }
        //
        //      ToolbarItem {
        //          Menu("Menu", systemImage: "ellipsis") {
        //              Button(hasCover ? "Remove Cover" : "Add Cover", systemImage: "trash") {
        //                  withAnimation {
        //                      hasCover.toggle()
        //                  }
        //              }
        //              Button(hasIcon ? "Remove Icon" : "Add Icon", systemImage: "trash") {
        //                  withAnimation {
        //                      hasIcon.toggle()
        //                  }
        //              }
        //              Button("Delete Page", systemImage: "trash", role: .destructive) { showingPageDeletionConfirmation = true }
        //                  .confirmationDialog("Delete page", isPresented: $showingPageDeletionConfirmation) {
        //                      Button("Delete", role: .destructive) {}
        //                      Button("Cancel", action: {})
        //                  } message: {
        //                      Text("Are you sure you want to delete this page?")
        //                  }
        //          }
        //        }
        //
        //
        //
        //      if titleIsFocused {
        //        ToolbarItem(placement: .confirmationAction) {
        //          Button(action: {
        //            withAnimation {
        //              titleIsFocused = false
        //            }
        //          }) {
        //            Label("Done", systemImage: "checkmark")
        //          }
        //          .modifier { content in
        //            if #available(iOS 26, macOS 26, *) {
        //              content.glassEffectID(UUID(), in: toolbarNamespace)
        //            } else {
        //              content
        //            }
        //          }
        //        }
        //      }
        //    }
        
        //    .modifier { content in
        //      if #available(iOS 26, macOS 26, *) {
        //        if hasCover {
        //          content.ignoresSafeArea(edges: .top)
        //        } else {
        //          content
        //        }
        //      } else {
        //        content
        //      }
        //    }
        
    }
    
    private func splitBlock(after block: Block, withText: String) {
        let newIndex = block.order + 1
        
        // 1. Shift existing blocks down
        // Use a local variable to ensure we are looking at all blocks
        for b in page.blocks {
            if b.order >= newIndex {
                b.order += 1
            }
        }
        
        // 2. Create the new block
        // Ensure the properties dictionary is initialized with the trailing text
        let newBlock = Block(
            page: page,
            order: newIndex,
            properties: ["text": withText]
        )
        
        modelContext.insert(newBlock)
        blockSelections[newBlock.id] = caretSelection(atStartOf: newBlock.text)
        pendingFocusBlockId = newBlock.id
        focusedItem = .block(newBlock.id)
    }
    
    private func handleBackspaceAtStart(for block: Block) {
        guard page.blocks.count > 1 else { return }
        guard let previousBlock = previousBlock(for: block) else { return }
        
        if !block.text.isEmpty {
            previousBlock.text += block.text
        }
        
        removeBlock(block)
        blockSelections[previousBlock.id] = caretSelection(atEndOf: previousBlock.text)
        pendingFocusBlockId = previousBlock.id
        focusedItem = .block(previousBlock.id)
    }
    
    private var isAnyBlockFocused: Bool {
        if case .block = focusedItem { return true }
        return false
    }
    
    private func createNewBlockAtEnd() {
        let newBlock = Block(page: page, order: sortedBlocks.count, properties: ["text": ""])
        modelContext.insert(newBlock)
        blockSelections[newBlock.id] = caretSelection(atStartOf: newBlock.text)
        pendingFocusBlockId = newBlock.id
        focusedItem = .block(newBlock.id)
    }
    
#if os(iOS)
    private func selectionBinding(for block: Block) -> Binding<NSRange?> {
        Binding(
            get: { blockSelections[block.id] },
            set: { newValue in
                if let newValue {
                    blockSelections[block.id] = newValue
                } else {
                    blockSelections.removeValue(forKey: block.id)
                }
            }
        )
    }
    
    private func caretSelection(atStartOf text: String) -> NSRange {
        return NSRange(location: 0, length: 0)
    }
    
    private func caretSelection(atEndOf text: String) -> NSRange {
        return NSRange(location: (text as NSString).length, length: 0)
    }
#else
    private func selectionBinding(for block: Block) -> Binding<TextSelection?> {
        Binding(
            get: { blockSelections[block.id] },
            set: { newValue in
                if let newValue {
                    blockSelections[block.id] = newValue
                } else {
                    blockSelections.removeValue(forKey: block.id)
                }
            }
        )
    }
    
    private func caretSelection(atStartOf text: String) -> TextSelection {
        let start = text.startIndex
        return TextSelection(range: start..<start)
    }
    
    private func caretSelection(atEndOf text: String) -> TextSelection {
        let end = text.endIndex
        return TextSelection(range: end..<end)
    }
#endif
    
    private func handleFocusChange(from: EditorFocus?, to: EditorFocus?) {
        guard case .block(let id) = from else { return }
        // Only clean up empty blocks when the user explicitly moves focus to the title.
        // Ignoring to==nil prevents accidentally deleting newly-created (still-empty) blocks
        // during the SwiftUI focus-reset that happens before the new view finishes rendering.
        guard to == .title else { return }
        if let block = page.blocks.first(where: { $0.id == id }) {
            let text = block.properties["text"] ?? ""
            if text.trimmingCharacters(in: .whitespaces).isEmpty && block.type == .paragraph {
                if page.blocks.count > 1 {
                    removeBlock(block)
                }
            }
        }
    }
    
    private func deleteBlock(block: Block) {
        // 1. Don't delete if it's the only block on the page
        guard page.blocks.count > 1 else { return }
        
        // 2. Find the block immediately before this one
        let previousBlock = previousBlock(for: block)
        
        // 3. Perform deletion and shifting
        withAnimation {
            removeBlock(block)
            
            // 4. Move focus to the previous block
            if let prev = previousBlock {
                // set the desired selection first
                blockSelections[prev.id] = caretSelection(atEndOf: prev.text)
                pendingFocusBlockId = prev.id
                focusedItem = .block(prev.id)
            } else {
                focusedItem = .title
            }
        }
    }
    
    private func previousBlock(for block: Block) -> Block? {
        let currentOrder = block.order
        return page.blocks
            .filter { $0.order < currentOrder && $0.parent == block.parent }
            .max(by: { $0.order < $1.order })
    }
    
    private func removeBlock(_ block: Block) {
        let currentOrder = block.order
        let blocksToShift = page.blocks.filter { $0.order > currentOrder }
        for b in blocksToShift {
            b.order -= 1
        }
        modelContext.delete(block)
        blockSelections.removeValue(forKey: block.id)
    }
    
    //  struct EmojiButton: View {
    //    @Binding var emoji: String  // <-- binding from parent
    //    @State private var textField: UITextField?
    //
    //    var body: some View {
    //      ZStack {
    //        Button {
    //          textField?.becomeFirstResponder()
    //        } label: {
    //          Text(emoji)
    //            .font(.system(size: 92))
    //            .frame(width: 92, height: 92)
    //        }
    //        .cornerRadius(8)
    //        .frame(width: 92, height: 92)
    //        .modifier { content in
    //          content.padding(.top, -92 / 2 - 16)
    //
    //        }
    //        .buttonStyle(PlainButtonStyle())
    //
    //        // hidden UITextField
    //        UITextFieldWrapper(text: $emoji, textField: $textField)
    //          .frame(width: 0, height: 0)
    //      }
    //    }
    //  }
    
    //#Preview {
    //  @Previewable @State var modelData = ModelData()
    //
    //  NavigationStack {
    //    PageView(page: Page())
    //      .environment(modelData)
    //  }
    //  .onGeometryChange(for: CGSize.self) { geometry in
    //    geometry.size
    //  } action: {
    //    modelData.windowSize = $0
    //  }
    //}
    
    //ScrollView {
    //                            VStack(spacing: 0) {
    //                                // Top image
    //                                Image("Italy")
    //                                    .resizable()
    //                                    .scaledToFill()
    //                                    .frame(height: 240)
    //                                    .frame(maxWidth: .infinity)
    //                                    .clipped()
    //
    //                                VStack(spacing: 16) {
    //                                    Text("🏠")
    //                                        .font(Font.system(size: 96))
    //                                        .lineSpacing(96)
    //                                        .frame(
    //                                            maxWidth: .infinity,
    //                                            alignment: .init(
    //                                                horizontal: .leading,
    //                                                vertical: .top
    //                                            )
    //                                        ).padding(.top, -64 - 8)
    //                                    Text("My Page")
    //                                        .font(
    //                                            Font.custom(
    //                                                "Merriweather",
    //                                                size: 34
    //                                            ).bold()
    //                                        )
    //                                        .frame(
    //                                            maxWidth: .infinity,
    //                                            alignment: .init(
    //                                                horizontal: .leading,
    //                                                vertical: .top
    //                                            )
    //                                        )
    //                                        .onAppear {
    //                                            isTitleVisible = true
    //                                            print("hi")
    //                                        }
    //                                        .onDisappear {
    //                                            isTitleVisible = false
    //                                            print("bye")
    //                                        }
    //
    //                                    // Content
    //                                    Text(
    //                                        String(
    //                                            repeating:
    //                                                "Lorem ipsum dolor sit amet",
    //                                            count: 100
    //                                        )
    //                                    )
    //
    //                                }.padding(16)
    //                            }
    //                        }
    //                        .toolbar {
    //                            ToolbarItem(placement: .principal) {
    //                                HStack(spacing: 6) {
    //                                    Text("🏠")
    //                                    Text("My Page")
    //                                        .font(.headline)
    //                                }
    //                                .padding()
    //                                .frame(height: 44)
    //                                .modifier { content in
    //                                    if #available(iOS 26, macOS 26, *) {
    //                                        content.glassEffect()
    //                                    } else {
    //                                        content
    //                                    }
    //                                }
    //                            }
    //                            ToolbarItem {
    //                                Menu("Menu", systemImage: "ellipsis") {
    //                                    Button("File", systemImage: "file") {}
    //                                    Button("Folder", systemImage: "file") {}
    //                                }
    //                            }
    //                        }
    //                        .ignoresSafeArea(edges: .top)
    //                        #if os(iOS)
    //                            .navigationBarTitleDisplayMode(.inline)
    //                            .toolbarBackground(.visible, for: .navigationBar)
    //                        #endif
}
