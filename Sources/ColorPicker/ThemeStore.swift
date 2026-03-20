import Foundation

struct ThemeStore {
    private static var fileURL: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = appSupport.appendingPathComponent("ColorPicker", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("themes.json")
    }

    static func loadAll() -> [Theme] {
        guard let data = try? Data(contentsOf: fileURL) else {
            return [Theme(name: "Default")]
        }
        let themes = (try? JSONDecoder().decode([Theme].self, from: data)) ?? []
        return themes.isEmpty ? [Theme(name: "Default")] : themes
    }

    static func saveAll(_ themes: [Theme]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(themes) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
