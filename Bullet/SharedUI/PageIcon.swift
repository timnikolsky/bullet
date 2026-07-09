import SwiftUI

struct PageIcon: View {
    var icon: String?
    var iconType: IconType?
    
    var body: some View {
        ZStack {
            if let icon {
                Text(icon)
                    .font(.system(size: 17))
            } else {
                Image(systemName: "doc")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.accentColor)
            }
        }
        .frame(width: 28, height: 28) // Unified frame size
    }
}
