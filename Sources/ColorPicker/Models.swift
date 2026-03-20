import Foundation

struct ThemeSlot: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var hexColor: String

    init(id: UUID = UUID(), name: String, hexColor: String = "#000000") {
        self.id = id
        self.name = name
        self.hexColor = hexColor
    }
}

struct Theme: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var slots: [ThemeSlot]

    init(id: UUID = UUID(), name: String, slots: [ThemeSlot]? = nil) {
        self.id = id
        self.name = name
        self.slots = slots ?? Self.defaultSlots()
    }

    static func defaultSlots() -> [ThemeSlot] {
        let names = ["primary", "secondary", "tertiary", "error", "warning", "success", "background", "foreground"]
        return names.map { ThemeSlot(name: $0) }
    }
}
