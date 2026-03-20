import SwiftUI

struct ThemeSelectorView: View {
    @ObservedObject var vm: ThemeViewModel
    @State private var isRenaming = false
    @State private var renameText = ""
    @State private var renamingThemeID: UUID?

    var body: some View {
        HStack(spacing: 8) {
            Picker("Theme", selection: $vm.selectedThemeID) {
                ForEach(vm.themes) { theme in
                    Text(theme.name).tag(Optional(theme.id))
                }
            }
            .labelsHidden()
            .frame(maxWidth: .infinity)

            Button(action: vm.createTheme) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            Menu {
                Button("Rename...") {
                    if let theme = vm.selectedTheme {
                        renameText = theme.name
                        renamingThemeID = theme.id
                        isRenaming = true
                    }
                }
                Button("Duplicate") {
                    if let id = vm.selectedThemeID {
                        vm.duplicateTheme(id)
                    }
                }
                Divider()
                Button("Delete", role: .destructive) {
                    if let id = vm.selectedThemeID {
                        vm.deleteTheme(id)
                    }
                }
                .disabled(vm.themes.count <= 1)
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 12))
            }
            .menuStyle(.borderlessButton)
            .frame(width: 24)
        }
        .sheet(isPresented: $isRenaming) {
            VStack(spacing: 16) {
                Text("Rename Theme")
                    .font(.headline)
                TextField("Theme name", text: $renameText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                HStack {
                    Button("Cancel") { isRenaming = false }
                        .keyboardShortcut(.cancelAction)
                    Button("Rename") {
                        if let id = renamingThemeID, !renameText.isEmpty {
                            vm.renameTheme(id, to: renameText)
                        }
                        isRenaming = false
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding(24)
        }
    }
}

extension ThemeViewModel {
    func createTheme() {
        createTheme(name: "New Theme")
    }
}
