import SwiftUI

#if os(iOS)
import UIKit
#endif

struct BlockView: View {
    @Bindable var block: Block
    @Environment(\.modelContext) private var modelContext
    var focusedItem: FocusState<EditorFocus?>.Binding
    
#if os(iOS)
    @Binding var selection: NSRange?
#else
    @Binding var selection: TextSelection?
#endif
    var pendingFocusId: Binding<UUID?>
    var onSplit: (Block, String) -> Void
    var onBackspaceAtStart: (Block) -> Void
    
    var body: some View {
        ZStack {
            switch block.type {
            case .paragraph:
#if os(iOS)
                editorField(font: .body, uiFont: .preferredFont(forTextStyle: .body))
#else
                editorField(font: .body)
#endif
            case .heading:
#if os(iOS)
                editorField(font: .title2, uiFont: .preferredFont(forTextStyle: .title2))
#else
                editorField(font: .title2)
#endif
            }
        }
        .padding(8)
#if os(iOS)
        .background(
            Color(
                focusedItem.wrappedValue == .block(block.id)
                ? .secondarySystemBackground : .systemBackground)
        )
        
#else
        .background(
            Color(
                focusedItem.wrappedValue == .block(block.id)
                ? .selectedContentBackgroundColor : .controlBackgroundColor)
        )
#endif
        .cornerRadius(8)
        .onAppear {
            applyPendingFocus()
        }
        .onChange(of: pendingFocusId.wrappedValue) { _ in
            applyPendingFocus()
        }
    }
    
#if os(iOS)
    @ViewBuilder
    private func editorField(font: Font, uiFont: UIFont) -> some View {
        BlockTextView(
            text: $block.text,
            selection: $selection,
            isFocused: isFocusedBinding,
            font: uiFont,
            onReturnKey: { range in handleEnterKey(atRange: range) },
            onBackspace: { handleBackspaceKey() }
        )
        .font(font)
        .id(block.id)
    }
#else
    @ViewBuilder
    private func editorField(font: Font) -> some View {
        TextField("Type something...", text: $block.text, selection: $selection, axis: .vertical)
            .font(font)
            .textFieldStyle(.plain)
            .focused(focusedItem, equals: .block(block.id))
            .onKeyPress(.return) {
                handleEnterKey()
                return .handled
            }
            .onKeyPress(.delete) {
                handleBackspaceKey() ? .handled : .ignored
            }
    }
#endif
    
    private var isFocusedBinding: Binding<Bool> {
        Binding(
            get: { focusedItem.wrappedValue == .block(block.id) },
            set: { newValue in
                if newValue {
                    focusedItem.wrappedValue = .block(block.id)
                } else if focusedItem.wrappedValue == .block(block.id) {
#if !os(iOS)
                    focusedItem.wrappedValue = nil
#endif
                }
            }
        )
    }
    
    private func applyPendingFocus() {
        guard pendingFocusId.wrappedValue == block.id else { return }
        focusedItem.wrappedValue = .block(block.id)
        pendingFocusId.wrappedValue = nil
    }
    
#if !os(iOS)
    private func handleEnterKey() {
        var textAfterCursor = ""
        
        guard let selection = selection else {
            onSplit(block, "")
            return
        }
        
        switch selection.indices {
        case .selection(let range):
            splitText(in: range, result: &textAfterCursor)
            setSelectionToEnd()
        case .multiSelection(let rangeSet):
            if let firstRange = rangeSet.ranges.first {
                splitText(in: firstRange, result: &textAfterCursor)
                setSelectionToEnd()
            }
        @unknown default:
            break
        }
        
        onSplit(block, textAfterCursor)
    }
    
    private func handleBackspaceKey() -> Bool {
        if block.text.isEmpty {
            onBackspaceAtStart(block)
            return true
        }
        
        guard let selection = selection else { return false }
        guard let range = selectionRange(from: selection) else { return false }
        guard range.isEmpty else { return false }
        guard range.lowerBound == block.text.startIndex else { return false }
        
        onBackspaceAtStart(block)
        return true
    }
    
    private func selectionRange(from selection: TextSelection) -> Range<String.Index>? {
        switch selection.indices {
        case .selection(let range):
            return range
        case .multiSelection(let rangeSet):
            return rangeSet.ranges.first
        @unknown default:
            return nil
        }
    }
#else
    private func handleEnterKey(atRange range: NSRange) {
        let nsText = block.text as NSString
        let start = min(range.location, nsText.length)
        let end = min(range.location + range.length, nsText.length)
        let prefix = nsText.substring(to: start)
        let suffix = end < nsText.length ? nsText.substring(from: end) : ""
        block.text = prefix
        setSelectionToEnd()
        onSplit(block, suffix)
    }
    
    private func handleBackspaceKey() -> Bool {
        if block.text.isEmpty {
            onBackspaceAtStart(block)
            return true
        }
        
        guard let sel = selection else { return false }
        if sel.location == 0 && sel.length == 0 {
            onBackspaceAtStart(block)
            return true
        }
        return false
    }
#endif
    
    private func splitText(in range: Range<String.Index>, result: inout String) {
        let fullText = block.text
        let prefix = fullText[..<range.lowerBound]
        let suffix = fullText[range.upperBound...]
        block.text = String(prefix)
        result = String(suffix)
    }
    
#if os(iOS)
    private func setSelectionToEnd() {
        let endLocation = (block.text as NSString).length
        selection = NSRange(location: endLocation, length: 0)
    }
#else
    private func setSelectionToEnd() {
        let endIndex = block.text.endIndex
        selection = TextSelection(range: endIndex..<endIndex)
    }
#endif
}

#if os(iOS)
private struct BlockTextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var selection: NSRange?
    var isFocused: Binding<Bool>
    var font: UIFont
    var onReturnKey: (NSRange) -> Void
    var onBackspace: () -> Bool
    
    func makeUIView(context: Context) -> BackspaceDetectingTextView {
        let view = BackspaceDetectingTextView()
        view.delegate = context.coordinator
        view.isScrollEnabled = false
        view.backgroundColor = .clear
        view.textContainerInset = .zero
        view.textContainer.lineFragmentPadding = 0
        view.font = font
        view.onDeleteBackward = onBackspace
        view.setContentHuggingPriority(.defaultHigh, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }
    
    func updateUIView(_ uiView: BackspaceDetectingTextView, context: Context) {
        context.coordinator.isUpdating = true
        
        if uiView.text != text {
            uiView.text = text
        }
        
        if let sel = selection {
            let nsText = text as NSString
            let location = min(sel.location, nsText.length)
            let length = min(sel.length, max(0, nsText.length - location))
            let clamped = NSRange(location: location, length: length)
            if uiView.selectedRange != clamped {
                uiView.selectedRange = clamped
            }
        }
        
        context.coordinator.isUpdating = false
        
        if isFocused.wrappedValue {
            if !uiView.isFirstResponder {
                DispatchQueue.main.async { [weak uiView] in
                    uiView?.becomeFirstResponder()
                }
            }
        } else {
            if uiView.isFirstResponder {
                uiView.resignFirstResponder()
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: BlockTextView
        var isUpdating = false
        
        init(_ parent: BlockTextView) {
            self.parent = parent
        }
        
        func textView(
            _ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String
        ) -> Bool {
            if text == "\n" {
                parent.onReturnKey(range)
                return false
            }
            return true
        }
        
        func textViewDidChange(_ textView: UITextView) {
            guard !isUpdating else { return }
            parent.text = textView.text ?? ""
        }
        
        func textViewDidChangeSelection(_ textView: UITextView) {
            guard !isUpdating else { return }
            let currentText = textView.text ?? ""
            if let range = Range(textView.selectedRange, in: currentText) {
                let ns = NSRange(range, in: currentText)
                parent.selection = ns
            } else {
                parent.selection = nil
            }
        }
        
        func textViewDidBeginEditing(_ textView: UITextView) {
            parent.isFocused.wrappedValue = true
        }
        
        func textViewDidEndEditing(_ textView: UITextView) {
            parent.isFocused.wrappedValue = false
        }
    }
}

private final class BackspaceDetectingTextView: UITextView {
    var onDeleteBackward: (() -> Bool)?
    
    override func deleteBackward() {
        if onDeleteBackward?() == true { return }
        super.deleteBackward()
    }
}
#endif
