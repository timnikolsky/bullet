#if os(iOS)
import UIKit
import SwiftUI

extension Character {
    var isSingleEmoji: Bool {
        unicodeScalars.first?.properties.isEmojiPresentation == true || unicodeScalars.count != 1
    }
}

final class EmojiTextField: UITextField {
    override var textInputMode: UITextInputMode? {
        UITextInputMode.activeInputModes.first { $0.primaryLanguage == "emoji" }
        ?? super.textInputMode
    }
}

struct EmojiInputField: UIViewRepresentable {
    @Binding var text: String
    
    func makeUIView(context: Context) -> EmojiTextField {
        let field = EmojiTextField()
        field.delegate = context.coordinator
        field.textAlignment = .center
        field.font = .systemFont(ofSize: 32)
        field.tintColor = .clear
        return field
    }
    
    func updateUIView(_ uiView: EmojiTextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
            uiView.selectedTextRange = uiView.textRange(from: uiView.endOfDocument, to: uiView.endOfDocument)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: EmojiInputField
        
        init(_ parent: EmojiInputField) {
            self.parent = parent
        }
        
        func textField(
            _ textField: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            let currentText = textField.text ?? ""
            guard let swiftRange = Range(range, in: currentText) else { return false }
            
            let resultingText = currentText.replacingCharacters(in: swiftRange, with: string)
            
            if resultingText.count > 1 {
                if (resultingText.suffix(1).first?.isSingleEmoji != true) {
                    return false
                }
                textField.text = String(resultingText.suffix(1))
                parent.text = textField.text ?? ""
                return false
            }
            
            if resultingText.isEmpty {
                parent.text = textField.text ?? ""
                return false
            }
            
            if !(resultingText.first?.isSingleEmoji == true) {
                parent.text = textField.text ?? ""
                return false
            }
            
            parent.text = resultingText
    
            return true
        }
    }
}
#endif
