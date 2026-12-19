import SwiftUI
import PhotosUI
import ImageIO

struct Editor: View {
    @Binding var layout: LayoutData
    @Binding var images: [UIImage?]
    @State var page: Int
    @State private var lock = false
    @State private var reset = false

    var body: some View {
        Form {
            Picker("场景", selection: $page) {
                Text("模拟锁屏").tag(0)
                Text("桌面").tag(1)
            }.pickerStyle(.segmented)
            Section {
                if page == 0 {
                    Button { lock = true } label: { Label("编辑模拟锁屏", systemImage: "clock") }
                } else {
                    NavigationLink { IconEditor(layout: $layout) } label: {
                        Label("桌面图标", systemImage: "square.grid.2x2")
                    }.accessibilityIdentifier("editIcons")
                }
                NavigationLink { WidgetEditor(layout: $layout, page: page) } label: {
                    Label(page == 0 ? "锁屏小组件" : "桌面小组件", systemImage: "rectangle.grid.1x2")
                }
            }
            IslandWallpaper(layout: $layout, images: $images, page: page).id(page)
            if page == 1 {
                Section("图标外观") {
                    Picker("风格", selection: $layout.ink) {
                        Text("透明").tag(0)
                        Text("染色").tag(1)
                        Text("彩色符号").tag(2)
                    }.pickerStyle(.segmented)
                    Toggle("显示名称", isOn: $layout.labels)
                }
            }
            Section {
                Text("星屿 · 独立界面模拟").font(.headline)
                Text("只改变应用内的外观，不会修改系统锁屏或桌面。照片和布局保存在本机。").font(.footnote)
                Button("恢复默认布局", role: .destructive) { reset = true }
            }
        }
        .fullScreenCover(isPresented: $lock) { LockEditor(layout: $layout, images: $images) }
        .confirmationDialog("还原两个场景的布局并删除自定义图标和小组件？", isPresented: $reset, titleVisibility: .visible) {
            Button("恢复默认布局", role: .destructive) {
                for app in layout.apps { if let name = app.photo { try? FileManager.default.removeItem(at: iconURL(name)) } }
                layout = LayoutData()
            }
        }
    }
}

func islandPhoto(_ item: PhotosPickerItem, limit: Int) async throws -> UIImage {
    let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceThumbnailMaxPixelSize: limit]
    guard let data = try await item.loadTransferable(type: Data.self),
          let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    else { throw CocoaError(.fileReadCorruptFile) }
    return UIImage(cgImage: image)
}

func islandSaveWall(_ image: UIImage?, page: Int) throws {
    let url = fileURL(page)
    if let image {
        guard let data = image.jpegData(compressionQuality: 0.9) else { throw CocoaError(.fileWriteUnknown) }
        try data.write(to: url, options: .atomic)
    } else if FileManager.default.fileExists(atPath: url.path) {
        try FileManager.default.removeItem(at: url)
    }
}

struct IslandWallpaper: View {
    @Binding var layout: LayoutData
    @Binding var images: [UIImage?]
    let page: Int
    var staged = false
    var onPhotoChange: (() -> Void)? = nil
    @State private var item: PhotosPickerItem?
    @State private var failed = false
    var body: some View {
        Section {
            SceneImage(id: layout.wall[page], custom: images[page])
                .overlay(Color.black.opacity(layout.shade)).frame(height: 170).clipShape(.rect(cornerRadius: 20))
            HStack {
                ForEach(names.indices, id: \.self) { i in
                    Button { layout.wall[page] = i } label: {
                        VStack {
                            SceneImage(id: i, custom: nil).frame(height: 60).clipShape(.rect(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(layout.wall[page] == i ? Color.white : .clear, lineWidth: 2))
                            Text(names[i]).font(.caption)
                        }
                    }.buttonStyle(.plain)
                }
            }
            PhotosPicker(selection: $item, matching: .images) {
                Label(item == nil ? "从照片选取壁纸" : "正在导入…", systemImage: "photo.on.rectangle.angled")
            }.disabled(item != nil)
            if images[page] != nil {
                Button("使用已导入的壁纸") { layout.wall[page] = 4 }
                Button("删除本场景的壁纸照片", role: .destructive) { apply(nil) }
            }
            if failed { Text("照片处理失败，请检查本机存储空间或换一张照片。").foregroundStyle(.red) }
            HStack { Text("整体压暗"); Slider(value: $layout.shade, in: 0...0.55) }
        } header: { Text(page == 0 ? "模拟锁屏壁纸" : "桌面壁纸") }
        footer: { Text("两个场景分别保存照片，共用压暗程度。") }
        .task(id: item) {
            guard let choice = item else { return }
            defer { item = nil }
            do {
                let image = try await islandPhoto(choice, limit: 2560)
                if !Task.isCancelled { apply(image) }
            } catch { failed = !Task.isCancelled }
        }
    }
    private func apply(_ photo: UIImage?) {
        do {
            if !staged { try islandSaveWall(photo, page: page) }
            images[page] = photo
            onPhotoChange?()
            if photo != nil { layout.wall[page] = 4 }
            else if layout.wall[page] == 4 { layout.wall[page] = page }
            failed = false
        } catch { failed = true }
    }
}
