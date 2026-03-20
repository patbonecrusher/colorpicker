import SwiftUI

struct ContentView: View {
    @StateObject private var vm = ThemeViewModel()
    @State private var exportFormat: ExportFormat = .json

    var body: some View {
        VStack(spacing: 16) {
            // Title
            Text("Theme Builder")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            // Theme selector bar
            ThemeSelectorView(vm: vm)

            Divider()

            // Slot list
            if let theme = vm.selectedTheme {
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(theme.slots) { slot in
                            ThemeSlotRow(
                                slot: slot,
                                onPick: { vm.pickColorForSlot(slot.id) },
                                onRename: { name in vm.renameSlot(slot.id, to: name) },
                                onDelete: { withAnimation { vm.removeSlot(slot.id) } },
                                onCopyHex: { copyToClipboard(slot.hexColor) }
                            )
                        }
                    }
                    .padding(.horizontal, 2)
                }
                .frame(minHeight: 200)

                Button(action: { withAnimation { vm.addSlot() } }) {
                    Label("Add Slot", systemImage: "plus.circle")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Divider()

            // Action bar
            HStack(spacing: 8) {
                Picker("Format", selection: $exportFormat) {
                    ForEach(ExportFormat.allCases, id: \.self) { fmt in
                        Text(fmt.rawValue).tag(fmt)
                    }
                }
                .frame(width: 120)

                Button(action: { vm.exportTheme(format: exportFormat) }) {
                    Label("Export Theme", systemImage: "square.and.arrow.up")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
                .disabled(vm.selectedTheme == nil)

                Button(action: { vm.exportAllThemes(format: exportFormat) }) {
                    Label("Export All", systemImage: "square.and.arrow.up.on.square")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            }
        }
        .padding(20)
        .frame(minWidth: 460, minHeight: 500)
    }
}

extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        onHover { inside in
            if inside {
                cursor.push()
            } else {
                NSCursor.pop()
            }
        }
    }
}
