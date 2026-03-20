import SwiftUI
import AppKit

class ThemeViewModel: ObservableObject {
    @Published var themes: [Theme]
    @Published var selectedThemeID: UUID?

    var selectedTheme: Theme? {
        themes.first { $0.id == selectedThemeID }
    }

    init() {
        let loaded = ThemeStore.loadAll()
        self.themes = loaded
        self.selectedThemeID = loaded.first?.id
    }

    // MARK: - Theme ops

    func createTheme(name: String = "New Theme") {
        let theme = Theme(name: name)
        themes.append(theme)
        selectedThemeID = theme.id
        save()
    }

    func deleteTheme(_ id: UUID) {
        guard themes.count > 1 else { return }
        themes.removeAll { $0.id == id }
        if selectedThemeID == id {
            selectedThemeID = themes.first?.id
        }
        save()
    }

    func renameTheme(_ id: UUID, to name: String) {
        guard let idx = themes.firstIndex(where: { $0.id == id }) else { return }
        themes[idx].name = name
        save()
    }

    func duplicateTheme(_ id: UUID) {
        guard let source = themes.first(where: { $0.id == id }) else { return }
        let newSlots = source.slots.map { ThemeSlot(name: $0.name, hexColor: $0.hexColor) }
        let copy = Theme(name: "\(source.name) Copy", slots: newSlots)
        themes.append(copy)
        selectedThemeID = copy.id
        save()
    }

    // MARK: - Slot ops

    func addSlot() {
        guard let idx = themeIndex else { return }
        let slot = ThemeSlot(name: "color-\(themes[idx].slots.count + 1)")
        themes[idx].slots.append(slot)
        save()
    }

    func removeSlot(_ slotID: UUID) {
        guard let idx = themeIndex else { return }
        themes[idx].slots.removeAll { $0.id == slotID }
        save()
    }

    func renameSlot(_ slotID: UUID, to name: String) {
        guard let idx = themeIndex,
              let si = themes[idx].slots.firstIndex(where: { $0.id == slotID }) else { return }
        themes[idx].slots[si].name = name
        save()
    }

    func setSlotColor(_ slotID: UUID, hex: String) {
        guard let idx = themeIndex,
              let si = themes[idx].slots.firstIndex(where: { $0.id == slotID }) else { return }
        themes[idx].slots[si].hexColor = hex
        save()
    }

    func pickColorForSlot(_ slotID: UUID) {
        let sampler = NSColorSampler()
        sampler.show { [weak self] selectedColor in
            guard let self, let selectedColor else { return }
            DispatchQueue.main.async {
                let srgb = selectedColor.usingColorSpace(.sRGB) ?? selectedColor
                self.setSlotColor(slotID, hex: srgb.hexString)
            }
        }
    }

    // MARK: - Export

    func exportTheme(format: ExportFormat) {
        guard let theme = selectedTheme else { return }
        ExportService.export(theme: theme, format: format)
    }

    func exportAllThemes(format: ExportFormat) {
        ExportService.exportAll(themes: themes, format: format)
    }

    // MARK: - Private

    private var themeIndex: Int? {
        themes.firstIndex { $0.id == selectedThemeID }
    }

    private func save() {
        ThemeStore.saveAll(themes)
    }
}
