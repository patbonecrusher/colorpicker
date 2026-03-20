import SwiftUI
import AppKit

struct ThemeSlotRow: View {
    let slot: ThemeSlot
    let onPick: () -> Void
    let onRename: (String) -> Void
    let onDelete: () -> Void
    let onCopyHex: () -> Void

    @State private var editingName: String
    @State private var copied = false

    init(slot: ThemeSlot,
         onPick: @escaping () -> Void,
         onRename: @escaping (String) -> Void,
         onDelete: @escaping () -> Void,
         onCopyHex: @escaping () -> Void) {
        self.slot = slot
        self.onPick = onPick
        self.onRename = onRename
        self.onDelete = onDelete
        self.onCopyHex = onCopyHex
        _editingName = State(initialValue: slot.name)
    }

    var body: some View {
        HStack(spacing: 8) {
            // Color swatch
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(nsColor: NSColor(hex: slot.hexColor) ?? .black))
                .frame(width: 32, height: 32)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(.quaternary, lineWidth: 1)
                )

            // Editable name
            TextField("Name", text: $editingName)
                .textFieldStyle(.plain)
                .font(.system(.body, design: .rounded))
                .frame(width: 90)
                .onSubmit { onRename(editingName) }
                .onChange(of: slot.name) { newValue in
                    editingName = newValue
                }

            // Hex value + copy
            Text(slot.hexColor)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 68, alignment: .leading)

            Button {
                onCopyHex()
                copied = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copied = false }
            } label: {
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 10))
                    .foregroundStyle(copied ? .green : .secondary)
                    .frame(width: 16, height: 16)
            }
            .buttonStyle(.plain)

            // Eyedropper - primary pick action
            Button(action: onPick) {
                Image(systemName: "eyedropper")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.primary)
                    .frame(width: 28, height: 28)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)

            // Delete
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 8))
    }
}
