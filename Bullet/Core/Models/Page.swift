
import Foundation
import SwiftData

@Model
class Page {
    var id: UUID = UUID()

    var title: String = "Untitled"
    var icon: String?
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
        self.id = UUID()
        self.title = title
        self.icon = "📄"
        self.creationDate = Date.now
        self.lastEditedDate = Date.now
        self.parent = parent
        self.blocks = [Block(page: self, type: .paragraph, order: 0, properties: ["text": ""], parent: nil, children: [])]
    }
}
//
//@Model
//class Page {
//    var id: UUID
//    var title: String
//    var icon: String?
//    
//    var parent: Page?
//    var children: [Page] = []
//    
//    var blocks: [Block] = []
//    
//    init(id: UUID = UUID(), title: String = "New Page", icon: String? = nil) {
//        self.id = id
//        self.title = title
//        self.icon = icon
//    }
//}
