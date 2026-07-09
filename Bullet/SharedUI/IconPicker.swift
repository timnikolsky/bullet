import SwiftUI

let emojiOptions: [String] = [
    "😀", "😃", "😄", "😁", "😆", "😅", "😂", "🙂", "😉", "😊",
    "😇", "🥰", "😍", "🤩", "😎", "🥳", "🤔", "🤨", "😐", "😴",
    "🤯", "🥺", "😭", "😤", "😱", "🤗", "🙃", "😬", "🤓", "😈",
    "👍", "👎", "👏", "🙌", "🤝", "💪", "🧠", "👀", "🔥", "✨",
    "🎉", "🎯", "🚀", "⭐️", "❤️", "💡", "📌", "📎", "📝", "📚",
    "💻", "📱", "🎨", "🎵", "☕️", "🍕", "🌱", "🌍", "☀️", "🌙",
]

struct IconPicker: View {
    @Binding var icon: String
    @Binding var iconType: IconType
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem](repeating: GridItem(.flexible()), count: 7)) {
                ForEach(emojiOptions, id: \.self) {emoji in
                    Button {
                        icon = emoji
                        iconType = .emoji
                        dismiss()
                    } label: {
                        Text(emoji)
                    }
                }
            }
        }
    }
}
