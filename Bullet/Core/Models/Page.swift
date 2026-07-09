import Foundation
import SwiftData

enum IconType: String, Codable {
    case emoji, image, sfSymbol
}

@Model
class Page {
    var id: UUID = UUID()
    
    var title: String = "Untitled"
    var icon: String = "📄"
    private var iconTypeRaw: String = IconType.emoji.rawValue
    var iconType: IconType {
        get { IconType(rawValue: iconTypeRaw) ?? .emoji }
        set { iconTypeRaw = newValue.rawValue }
    }
    var creationDate: Date = Date.now
    var lastEditedDate: Date = Date.now
    
    var parent: Page?
    
    @Relationship(deleteRule: .cascade, inverse: \Page.parent)
    var children: [Page]? = []
    
    @Relationship(deleteRule: .cascade, inverse: \Block.page)
    var blocksStorage: [Block]? = []
    
    var blocks: [Block] {
        get { blocksStorage ?? [] }
        set { blocksStorage = newValue }
    }
    
    init(title: String = "Untitled", parent: Page? = nil) {
        self.parent = parent
        self.blocks = [
            Block(
                page: self, type: .paragraph, order: 0, properties: ["text": ""], parent: nil, children: [])
        ]
    }
}
