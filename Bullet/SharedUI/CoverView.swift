import SwiftUI

struct CoverView: View {
    var cover: Cover?
    
    var body: some View {
        #if os(iOS)
        if let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
        }
        #else
        if let nsImage = NSImage(data: data) {
            Image(nsImage: nsImage)
        }
        #endif
    }
}
