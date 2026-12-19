import SwiftUI

struct LockEditor: View {
    @Binding var layout: LayoutData
    @Binding var images: [UIImage?]
    var onDone: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var draft: LayoutData
    @State private var photos: [UIImage?]
    @State private var sheet: Slot?
    @State private var selected = "clock"
    @State private var failed = false
    @State private var photoChanged = false
    private enum Slot: Int, Identifiable {
        case clock, widgets, wall
        var id: Int { rawValue }
    }
    init(layout: Binding<LayoutData>, images: Binding<[UIImage?]>, onDone: (() -> Void)? = nil) {
        _layout = layout
        _images = images
        self.onDone = onDone
        _draft = State(initialValue: layout.wrappedValue)
        _photos = State(initialValue: images.wrappedValue)
    }
    var body: some View {
        ZStack {
            SceneImage(id: draft.wall[0], custom: photos[0]).ignoresSafeArea()
            Color.black.opacity(draft.shade).ignoresSafeArea()
            VStack(spacing: 10) {
                HStack {
                    Button("取消") { close() }.buttonStyle(.glass)
                    Spacer(minLength: 4)
                    Text("星屿 · 模拟锁屏编辑").font(.subheadline.bold()).lineLimit(1).minimumScaleFactor(0.6)
                        .padding(12).glassEffect()
                    Spacer(minLength: 4)
                    Button("完成") { commit() }.buttonStyle(.glassProminent)
                }.padding(.horizontal, 14)
                GeometryReader { g in
                    TimelineView(.periodic(from: .now, by: 1)) { tick in
                        ScrollView {
                            VStack(spacing: 22) {
                                clock(tick.date, g.size.width)
                                sidebar(tick.date)
                            }.padding(16)
                        }
                    }
                }
                GlassEffectContainer(spacing: 12) {
                    HStack(spacing: 12) {
                        Button("壁纸", systemImage: "photo") { sheet = .wall }
                        Button("时钟", systemImage: "clock") { selected = "clock"; sheet = .clock }
                        Button("小组件", systemImage: "square.grid.2x2") { sheet = .widgets }
                    }.buttonStyle(.glass)
                }.padding(.bottom, 12)
            }.padding(.top, 10).foregroundStyle(.white)
        }
        .sheet(item: $sheet) { slot in
            NavigationStack {
                Group {
                    switch slot {
                    case .clock: settings
                    case .widgets: WidgetEditor(layout: $draft)
                    case .wall: Form { IslandWallpaper(layout: $draft, images: $photos, page: 0, staged: true) { photoChanged = true } }.navigationTitle("锁屏壁纸")
                    }
                }.toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { sheet = nil } } }
            }.presentationDetents([.medium, .large])
        }
        .alert("未能保存壁纸，请检查本机存储空间。", isPresented: $failed) { Button("好") {} }
    }
    private func outline(_ id: String) -> some View {
        RoundedRectangle(cornerRadius: 24).stroke(selected == id ? Color.cyan : .white.opacity(0.8),
            style: StrokeStyle(lineWidth: 2, dash: [7, 5])).padding(-4)
    }
    private func clock(_ date: Date, _ width: CGFloat) -> some View {
        let size = min(Double(width) * (width > 740 ? 0.20 : 0.24), 195) * draft.clockSize
        return Button { selected = "clock"; sheet = .clock } label: {
            VStack(spacing: 0) {
                Text(stamp(date, "M月d日 EEEE") + (draft.lunar ? " · " + lunarDate(date) : ""))
                    .font(.system(size: width > 740 ? 22 : 16, weight: .medium)).lineLimit(1).minimumScaleFactor(0.65)
                ClockFace(date: date, layout: draft, size: size)
            }.padding(10).contentShape(Rectangle()).overlay { outline("clock") }
        }.buttonStyle(.plain)
    }
    private func sidebar(_ date: Date) -> some View {
        LazyVStack(alignment: .leading, spacing: 20) {
            ForEach(draft.panels[0]) { item in
                Button { selected = item.id; sheet = .widgets } label: {
                    IslandPanelPreview(item: item, date: date).frame(width: 165)
                        .overlay { outline(item.id) }
                }.buttonStyle(.plain)
            }
            Button("编辑小组件", systemImage: "plus.circle") { sheet = .widgets }.buttonStyle(.glass)
        }.padding(.leading, 12)
    }
    private var settings: some View {
        Form {
            Picker("字体", selection: $draft.font) {
                Text("轻盈圆体").tag(0)
                Text("半粗体").tag(1)
                Text("衬线体").tag(2)
            }.pickerStyle(.segmented)
            HStack {
                Text("大小")
                Slider(value: $draft.clockSize, in: 0.7...1.25, step: 0.05)
                Text(draft.clockSize, format: .percent.precision(.fractionLength(0))).monospacedDigit()
            }
            Picker("颜色", selection: $draft.clockTint) {
                ForEach(clockColors.indices, id: \.self) { i in
                    Text(["白色", "蓝色", "紫色", "粉色", "暖黄"][i]).tag(i)
                }
            }
            Toggle("玻璃时钟", isOn: $draft.clockGlass)
            Toggle("显示农历", isOn: $draft.lunar)
        }.navigationTitle("时钟与日期").navigationBarTitleDisplayMode(.inline)
    }
    private func close() { onDone?(); dismiss() }
    private func commit() {
        do {
            if photoChanged {
                try islandSaveWall(photos[0], page: 0)
                images[0] = photos[0]
            }
            layout = draft
            close()
        } catch { failed = true }
    }
}
