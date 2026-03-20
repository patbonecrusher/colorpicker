import AppKit
import UniformTypeIdentifiers

enum ExportFormat: String, CaseIterable {
    case json = "JSON"
    case css = "CSS"
    case yaml = "YAML"

    var fileExtension: String {
        switch self {
        case .json: return "json"
        case .css: return "css"
        case .yaml: return "yaml"
        }
    }

    var contentType: UTType {
        switch self {
        case .json: return .json
        case .css: return UTType(filenameExtension: "css") ?? .plainText
        case .yaml: return UTType(filenameExtension: "yaml") ?? .plainText
        }
    }
}

struct ExportService {
    static func export(theme: Theme, format: ExportFormat) {
        let content = render(theme: theme, format: format)
        let filename = "\(theme.name.lowercased().replacingOccurrences(of: " ", with: "-")).\(format.fileExtension)"
        showSavePanel(content: content, filename: filename, format: format, title: "Export Theme")
    }

    static func exportAll(themes: [Theme], format: ExportFormat) {
        let content = renderAll(themes: themes, format: format)
        showSavePanel(content: content, filename: "all-themes.\(format.fileExtension)", format: format, title: "Export All Themes")
    }

    private static func showSavePanel(content: String, filename: String, format: ExportFormat, title: String) {
        let panel = NSSavePanel()
        panel.title = title
        panel.nameFieldStringValue = filename
        panel.allowedContentTypes = [format.contentType]
        panel.canCreateDirectories = true

        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try content.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                let alert = NSAlert()
                alert.messageText = "Export Failed"
                alert.informativeText = error.localizedDescription
                alert.runModal()
            }
        }
    }

    // MARK: - Single theme

    static func render(theme: Theme, format: ExportFormat) -> String {
        switch format {
        case .json: return renderJSON(theme)
        case .css: return renderCSS(theme)
        case .yaml: return renderYAML(theme)
        }
    }

    private static func renderJSON(_ theme: Theme) -> String {
        var lines = ["{"]
        for (i, slot) in theme.slots.enumerated() {
            let comma = i < theme.slots.count - 1 ? "," : ""
            let key = slot.name.lowercased().replacingOccurrences(of: " ", with: "-")
            lines.append("  \"\(key)\": \"\(slot.hexColor)\"\(comma)")
        }
        lines.append("}")
        return lines.joined(separator: "\n")
    }

    private static func renderCSS(_ theme: Theme) -> String {
        var lines = [":root {"]
        for slot in theme.slots {
            let key = slot.name.lowercased().replacingOccurrences(of: " ", with: "-")
            lines.append("  --color-\(key): \(slot.hexColor);")
        }
        lines.append("}")
        return lines.joined(separator: "\n")
    }

    private static func renderYAML(_ theme: Theme) -> String {
        theme.slots.map { slot in
            let key = slot.name.lowercased().replacingOccurrences(of: " ", with: "-")
            return "\(key): \"\(slot.hexColor)\""
        }.joined(separator: "\n")
    }

    // MARK: - All themes

    static func renderAll(themes: [Theme], format: ExportFormat) -> String {
        switch format {
        case .json: return renderAllJSON(themes)
        case .css: return renderAllCSS(themes)
        case .yaml: return renderAllYAML(themes)
        }
    }

    private static func themeKey(_ theme: Theme) -> String {
        theme.name.lowercased().replacingOccurrences(of: " ", with: "-")
    }

    private static func slotKey(_ slot: ThemeSlot) -> String {
        slot.name.lowercased().replacingOccurrences(of: " ", with: "-")
    }

    private static func renderAllJSON(_ themes: [Theme]) -> String {
        var lines = ["{"]
        for (ti, theme) in themes.enumerated() {
            let tComma = ti < themes.count - 1 ? "," : ""
            lines.append("  \"\(themeKey(theme))\": {")
            for (si, slot) in theme.slots.enumerated() {
                let sComma = si < theme.slots.count - 1 ? "," : ""
                lines.append("    \"\(slotKey(slot))\": \"\(slot.hexColor)\"\(sComma)")
            }
            lines.append("  }\(tComma)")
        }
        lines.append("}")
        return lines.joined(separator: "\n")
    }

    private static func renderAllCSS(_ themes: [Theme]) -> String {
        themes.map { theme in
            let selector = "[data-theme=\"\(themeKey(theme))\"]"
            var lines = ["\(selector) {"]
            for slot in theme.slots {
                lines.append("  --color-\(slotKey(slot)): \(slot.hexColor);")
            }
            lines.append("}")
            return lines.joined(separator: "\n")
        }.joined(separator: "\n\n")
    }

    private static func renderAllYAML(_ themes: [Theme]) -> String {
        themes.map { theme in
            var lines = ["\(themeKey(theme)):"]
            for slot in theme.slots {
                lines.append("  \(slotKey(slot)): \"\(slot.hexColor)\"")
            }
            return lines.joined(separator: "\n")
        }.joined(separator: "\n\n")
    }
}
