import Foundation
import SwiftData

enum BlockType: String, Codable, CaseIterable {
    case paragraph
    case heading
}

@Model
class Block {
    var id: UUID = UUID()

    var type: BlockType = BlockType.paragraph
    var properties: [String: String] = [:]

    var page: Page?

    var parent: Block?
    @Relationship(deleteRule: .cascade, inverse: \Block.parent)
    var children: [Block]? = []

    var order: Int = 0

    init(page: Page?, type: BlockType = .paragraph, order: Int = 0, properties: [String: String], parent: Block? = nil, children: [Block] = []) {
        self.id = UUID()
        self.type = type
        self.properties = properties
        self.page = page
        self.parent = parent
        self.children = children
        self.order = order
    }
    
    var text: String {
        get { properties["text"] ?? "" }
        set { properties["text"] = newValue }
    }
}
