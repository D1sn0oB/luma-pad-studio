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
        GeometryReader { geo in
            ZStack {
                SceneImage(id: draft.wall[0], custom: photos[0]).ignoresSafeArea()
                Color.black.opacity(draft.shade).ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        Button("取消") { close() }.buttonStyle(.glass)
                        Spacer()
                        Button("完成") { commit() }.buttonStyle(.glassProminent)
                    }.padding(.horizontal, 18).padding(.top, 8).padding(.bottom, 2)
                    TimelineView(.periodic(from: .now, by: 1)) { tick in
                        GeometryReader { area in
                            if area.size.width > 680 {
                                ZStack(alignment: .topLeading) {
                                    clock(tick.date, area.size.width).frame(maxWidth: .infinity).padding(.top, 8)
                                    sidebar(tick.date).frame(width: 184).padding(.leading, 20)
                                        .padding(.top, max(108, area.size.height * 0.24))
                                }
                            } else {
                                ScrollView {
                                    VStack(spacing: 20) {
                                        clock(tick.date, area.size.width)
                                        sidebar(tick.date).frame(maxWidth: .infinity, alignment: .leading)
                                    }.padding(.horizontal, 8).padding(.vertical, 12)
                                }.scrollIndicators(.hidden)
                            }
                        }
                    }
                    GlassEffectContainer(spacing: 12) {
                        HStack(spacing: 12) {
                            Button("壁纸", systemImage: "photo") { sheet = .wall }
                            Button("时钟", systemImage: "clock") { selected = "clock"; sheet = .clock }
                            Button("小组件", systemImage: "square.grid.2x2") { sheet = .widgets }
                        }.buttonStyle(.glass)
                    }.padding(.vertical, 10)
                }.foregroundStyle(.white)
            }
        }
        .sheet(item: $sheet) { slot in
            NavigationStack {
                Group {
                    switch slot {
                    case .clock: settings
                    case .widgets: WidgetEditor(layout: $draft, page: 0)
                    case .wall: Form { IslandWallpaper(layout: $draft, images: $photos, page: 0, staged: true) { photoChanged = true } }.navigationTitle("锁屏壁纸")
                    }
                }.toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { sheet = nil } } }
            }.presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
        }
        .alert("未能保存壁纸，请检查本机存储空间。", isPresented: $failed) { Button("好") {} }
    }
    private func outline(_ id: String) -> some View {
        RoundedRectangle(cornerRadius: 27).stroke(selected == id ? Color.cyan : .white.opacity(0.85),
            style: StrokeStyle(lineWidth: 1.8, dash: [7, 5])).padding(-4)
    }
    private func clock(_ date: Date, _ width: CGFloat) -> some View {
        let landscape = width > 680
        let size = min(Double(width) * (landscape ? 0.165 : 0.22), landscape ? 205 : 166) * draft.clockSize
        return Button { selected = "clock"; sheet = .clock } label: {
            VStack(spacing: 2) {
                Text(stamp(date, "M月d日 EEE") + (draft.lunar ? " · " + lunarDate(date) : ""))
                    .font(.system(size: landscape ? 18 : 15, weight: .medium)).lineLimit(1).minimumScaleFactor(0.65)
                ClockFace(date: date, layout: draft, size: size)
            }
            .padding(.horizontal, 24).padding(.vertical, 12).contentShape(Rectangle())
            .overlay { outline("clock") }
        }.buttonStyle(.plain).accessibilityLabel("编辑时间与日期")
    }
    private func sidebar(_ date: Date) -> some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(draft.panels[0]) { item in
                Button { selected = item.id; sheet = .widgets } label: {
                    LockWidgetCard(item: item, date: date, end: 0).frame(width: 176, height: 80)
                        .overlay { outline(item.id) }
                }.buttonStyle(.plain).accessibilityLabel("编辑小组件 " + item.title)
            }
            Button("编辑小组件", systemImage: "plus.circle") { sheet = .widgets }
                .font(.caption).buttonStyle(.glass)
        }
    }
    private var settings: some View {
        Form {
            Section("时间样式") {
                Picker("字体", selection: $draft.font) {
                    Text("轻盈圆体").tag(0)
                    Text("饱满圆体").tag(1)
                    Text("衬线体").tag(2)
                }.pickerStyle(.segmented)
                HStack {
                    Text("大小")
                    Slider(value: $draft.clockSize, in: 0.7...1.25, step: 0.05)
                    Text(draft.clockSize, format: .percent.precision(.fractionLength(0))).monospacedDigit()
                }
                Picker("色调", selection: $draft.clockTint) {
                    ForEach(clockColors.indices, id: \.self) { i in
                        Text(["透明白", "冰川蓝", "暮光紫", "樱花粉", "暖阳金"][i]).tag(i)
                    }
                }
                Toggle("液态玻璃", isOn: $draft.clockGlass)
                Toggle("显示农历日期", isOn: $draft.lunar)
            }
            Section {
                Text("液态玻璃使用系统材质，会随壁纸颜色产生折射和高光。").font(.footnote).foregroundStyle(.secondary)
            }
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
