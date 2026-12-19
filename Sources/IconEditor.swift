import SwiftUI
import PhotosUI

struct IconEditor: View {
    @Binding var layout: LayoutData
    @State private var draft: AppItem?
    var body: some View {
        List {
            Section {
                Button {
                    draft = AppItem(title: "新图标", symbol: "sparkles")
                } label: { Label("添加图标", systemImage: "plus.circle.fill") }
                .accessibilityIdentifier("addIconButton")
                EditButton()
            }
            Section {
                ForEach(layout.apps) { app in
                    Button { draft = app } label: {
                        HStack(spacing: 12) {
                            AppGlyph(item: app, style: layout.ink)
                            Text(app.title).lineLimit(1)
                            Spacer()
                            Image(systemName: "pencil")
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
                .onMove { layout.apps.move(fromOffsets: $0, toOffset: $1) }
                .onDelete { offsets in
                    let files = offsets.compactMap { layout.apps[$0].photo }
                    layout.apps.remove(atOffsets: offsets)
                    for file in files { discard(file) }
                }
            } footer: { Text("点按修改，左滑删除，进入编辑后拖动排序。图标只打开应用内的工具或演示页面。可在编辑页打开“在程序坞中显示”。") }
        }
        .navigationTitle("桌面图标").navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { app in
            IslandIconForm(item: app, style: layout.ink) { value in
                if let i = layout.apps.firstIndex(where: { $0.id == value.id }) {
                    let old = layout.apps[i].photo
                    layout.apps[i] = value
                    if let old { discard(old) }
                } else { layout.apps.append(value) }
            }
        }
    }
    private func discard(_ name: String) {
        if !layout.apps.contains(where: { $0.photo == name }) { try? FileManager.default.removeItem(at: iconURL(name)) }
    }
}

private struct IslandIconForm: View {
    @State var item: AppItem
    let style: Int
    let save: (AppItem) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var pick: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var failed = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 15) {
                        if let photo {
                            Image(uiImage: photo).resizable().scaledToFill().frame(width: 66, height: 66).clipShape(.rect(cornerRadius: 21))
                        } else { AppGlyph(item: item, style: style).accessibilityHidden(true) }
                        TextField("显示名称", text: $item.title).accessibilityIdentifier("iconTitleField")
                    }.accessibilityElement(children: .contain)
                    Picker("打开内容", selection: $item.action) {
                        Text("演示页面").tag(-1)
                        ForEach(titles.indices, id: \.self) { i in Text(titles[i]).tag(i) }
                    }
                    Toggle("在程序坞中显示", isOn: $item.inDock)
                }
                Section {
                    PhotosPicker(selection: $pick, matching: .images) {
                        Label(pick == nil ? "使用照片图标" : "正在导入…", systemImage: "photo")
                    }.disabled(pick != nil)
                    if item.photo != nil || photo != nil {
                        Button("改用系统符号") { item.photo = nil; photo = nil }
                    }
                    if failed { Text("无法处理照片，请检查存储空间或换一张。").foregroundStyle(.red) }
                } footer: { Text("照片只保存在本机，最长边为 512 像素。") }
                if photo == nil && item.photo == nil {
                    IslandSymbolPicker(symbol: $item.symbol, tint: $item.tint)
                    if style == 0 { Text("原生风格使用彩色渐变图标，可在桌面外观中切换为液态玻璃或深色简约。").font(.footnote) }
                }
            }
            .navigationTitle("编辑图标").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { commit() }.disabled(pick != nil || item.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .task(id: pick) {
                guard let choice = pick else { return }
                defer { pick = nil }
                do { photo = try await islandPhoto(choice, limit: 512); failed = false }
                catch { failed = !Task.isCancelled }
            }
        }
    }
    private func commit() {
        if let photo {
            let name = "icon-\(UUID().uuidString).jpg"
            guard let data = photo.jpegData(compressionQuality: 0.9) else { failed = true; return }
            do { try data.write(to: iconURL(name), options: .atomic) }
            catch { failed = true; return }
            item.photo = name
        }
        save(item)
        dismiss()
    }
}

struct IslandSymbolPicker: View {
    @Binding var symbol: String
    @Binding var tint: Int
    private let colors = Array(hueNames.prefix(hues.count))
    private let symbols = glyphs + ["video.fill", "folder.fill", "checklist", "map.fill", "house.fill", "camera.fill", "a.circle.fill", "pencil.and.outline", "gearshape.fill", "safari.fill", "envelope.fill", "music.note", "person.crop.circle.fill", "sparkles", "heart.fill", "leaf.fill", "sun.max.fill", "book.fill", "gamecontroller.fill", "pawprint.fill", "airplane", "cup.and.saucer.fill", "globe", "star.fill", "bolt.fill", "photo.fill", "cloud.sun.fill", "timer", "die.face.5.fill", "paintpalette.fill", "moon.stars.fill"]
    var body: some View {
        Section("系统符号") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))]) {
                ForEach(Array(Set(symbols)).sorted(), id: \.self) { name in
                    Button { symbol = name } label: {
                        Image(systemName: name).font(.title2).frame(width: 44, height: 44)
                            .foregroundStyle(hues[max(0, min(hues.count - 1, tint))]).background(symbol == name ? Color.white.opacity(0.18) : .clear, in: .rect(cornerRadius: 12))
                    }.buttonStyle(.plain)
                }
            }
            Picker("颜色", selection: $tint) {
                ForEach(hues.indices, id: \.self) { i in Text(colors[min(i, colors.count - 1)]).tag(i) }
            }
        }
    }
}
