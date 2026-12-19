import SwiftUI
import PhotosUI

@main struct Luma: App {
    var body: some Scene {
        WindowGroup { Studio().environment(\.locale, Locale(identifier: "zh_CN")).preferredColorScheme(.dark) }
    }
}
let names = ["暮山", "青屿", "晚霞", "深蓝"]
let titles = ["日历", "时钟", "天气", "呼吸", "风景", "专注", "骰子", "配色", "月相", "设置"]
let glyphs = ["calendar", "clock.fill", "cloud.sun.fill", "wind", "photo.fill", "timer", "die.face.5.fill", "paintpalette.fill", "moon.stars.fill", "slider.horizontal.3"]
let widgets = [0, 1, 2, 4, 5, 8]
let zh = Locale(identifier: "zh_CN")
let hueNames = ["青绿", "蓝", "雪白", "碧绿", "橙", "石墨", "海蓝", "银灰", "灰", "暖金", "湛蓝", "天蓝", "玫红", "雪白", "琥珀", "晴空", "深蓝", "翠绿"]
let hues: [Color] = [.green, .blue, .white, .teal, .orange, .gray, Color(red: 0.16, green: 0.45, blue: 0.96), Color(red: 0.82, green: 0.84, blue: 0.87), Color(red: 0.52, green: 0.54, blue: 0.57), Color(red: 1, green: 0.63, blue: 0.22), Color(red: 0.22, green: 0.61, blue: 1), Color(red: 0.38, green: 0.77, blue: 1), Color(red: 0.98, green: 0.27, blue: 0.38), .white, Color(red: 0.98, green: 0.74, blue: 0.18), Color(red: 0.38, green: 0.74, blue: 1), Color(red: 0.16, green: 0.20, blue: 0.28), Color(red: 0.20, green: 0.85, blue: 0.45)]
let iconPalettes: [[Color]] = [
    [Color(red: 0.36, green: 0.94, blue: 0.38), Color(red: 0.04, green: 0.69, blue: 0.20)],
    [Color(red: 0.34, green: 0.79, blue: 1.00), Color(red: 0.04, green: 0.45, blue: 0.97)],
    [Color(red: 1.00, green: 1.00, blue: 1.00), Color(red: 0.91, green: 0.92, blue: 0.94)],
    [Color(red: 0.23, green: 0.86, blue: 0.68), Color(red: 0.08, green: 0.57, blue: 0.44)],
    [Color(red: 1.00, green: 0.69, blue: 0.23), Color(red: 1.00, green: 0.40, blue: 0.05)],
    [Color(red: 0.43, green: 0.45, blue: 0.47), Color(red: 0.21, green: 0.22, blue: 0.24)],
    [Color(red: 0.23, green: 0.65, blue: 1.00), Color(red: 0.00, green: 0.37, blue: 0.96)],
    [Color(red: 0.98, green: 0.98, blue: 0.98), Color(red: 0.78, green: 0.80, blue: 0.83)],
    [Color(red: 0.72, green: 0.74, blue: 0.76), Color(red: 0.46, green: 0.48, blue: 0.51)],
    [Color(red: 1.00, green: 0.79, blue: 0.30), Color(red: 0.98, green: 0.35, blue: 0.56)],
    [Color(red: 0.30, green: 0.75, blue: 1.00), Color(red: 0.04, green: 0.38, blue: 0.96)],
    [Color(red: 0.38, green: 0.80, blue: 1.00), Color(red: 0.05, green: 0.38, blue: 0.99)],
    [Color(red: 1.00, green: 0.30, blue: 0.38), Color(red: 0.92, green: 0.07, blue: 0.32)],
    [Color(red: 1.00, green: 1.00, blue: 1.00), Color(red: 0.93, green: 0.93, blue: 0.95)],
    [Color(red: 0.99, green: 0.74, blue: 0.32), Color(red: 0.91, green: 0.46, blue: 0.12)],
    [Color(red: 0.36, green: 0.77, blue: 1.00), Color(red: 0.10, green: 0.42, blue: 0.92)],
    [Color(red: 0.18, green: 0.20, blue: 0.24), Color(red: 0.04, green: 0.05, blue: 0.07)],
    [Color(red: 0.24, green: 0.88, blue: 0.42), Color(red: 0.06, green: 0.65, blue: 0.27)]
]
func stamp(_ date: Date, _ format: String, zone: String? = nil) -> String {
    let f = DateFormatter(); f.locale = zh; f.dateFormat = format
    if let zone { f.timeZone = TimeZone(identifier: zone) }
    return f.string(from: date)
}
func phase(_ date: Date) -> String {
    let cycles = (date.timeIntervalSince1970 - 947182440) / 2551442.9
    let i = Int(((cycles - floor(cycles)) * 8).rounded()) % 8
    return ["新月", "蛾眉月", "上弦月", "盈凸月", "满月", "亏凸月", "下弦月", "残月"][i]
}
func remaining(_ end: Double, _ date: Date) -> String {
    if end == 0 { return "25:00" }
    let n = max(0, Int(ceil(end - date.timeIntervalSince1970)))
    return n == 0 ? "已完成" : String(format: "%02d:%02d", n / 60, n % 60)
}
func lunarDate(_ date: Date) -> String {
    let calendar = Calendar(identifier: .chinese)
    let d = calendar.component(.day, from: date)
    let m = calendar.component(.month, from: date)
    let months = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"]
    let days = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"]
    return months[max(0, min(11, m - 1))] + days[max(0, min(29, d - 1))]
}
func widgetPrimary(_ item: WidgetItem, _ date: Date, _ end: Double) -> String {
    switch item.kind {
    case 0: return stamp(date, "d日 EEE")
    case 1: return stamp(date, "HH:mm")
    case 2: return "22°"
    case 4: return item.text.isEmpty ? stamp(date, "M月d日") : item.text
    case 5: return remaining(end, date)
    case 8: return phase(date)
    default: return item.text.isEmpty ? item.title : item.text
    }
}
func widgetSubtitle(_ item: WidgetItem, _ date: Date) -> String {
    if !item.detail.isEmpty { return item.detail }
    switch item.kind {
    case 0: return stamp(date, "yyyy年M月")
    case 1: return "本地时间"
    case 2: return "晴朗 · 示例天气"
    case 4: return stamp(date, "yyyy年 · 回顾")
    case 5: return "专注计时"
    case 8: return "月相估算"
    default: return "自定义小组件"
    }
}
struct AppItem: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var title: String
    var symbol: String
    var action: Int = -1
    var photo: String? = nil
    var tint = 0
    var inDock = false
}
struct WidgetItem: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var kind: Int
    var title: String
    var text = ""
    var detail = ""
    var symbol = "sparkles"
    var tint = 0
    static func preset(_ kind: Int) -> Self {
        switch kind {
        case 4: return WidgetItem(kind: 4, title: "照片", symbol: "photo.fill", tint: 9)
        case 8: return WidgetItem(kind: 8, title: "月相", symbol: "moon.stars.fill", tint: 8)
        default: return WidgetItem(kind: kind, title: titles[kind], symbol: glyphs[kind], tint: kind)
        }
    }
}
struct LayoutData: Codable, Equatable {
    var wall = [3, 0]
    var panels = [[WidgetItem.preset(2), WidgetItem.preset(8)], [WidgetItem.preset(0), WidgetItem.preset(4), WidgetItem.preset(1)]]
    var apps = LayoutData.seedApps()
    var ink = 0
    var font = 1
    var labels = true
    var shade = 0.04
    var clockSize = 1.0
    var clockTint = 0
    var lunar = true
    var clockGlass = true
    static func seedApps() -> [AppItem] {
        [
            AppItem(title: "FaceTime通话", symbol: "video.fill", action: -1, tint: 0),
            AppItem(title: "文件", symbol: "folder.fill", action: -1, tint: 1),
            AppItem(title: "提醒事项", symbol: "checklist", action: 0, tint: 2),
            AppItem(title: "地图", symbol: "map.fill", action: 4, tint: 3),
            AppItem(title: "家庭", symbol: "house.fill", action: -1, tint: 4),
            AppItem(title: "App Store", symbol: "a.circle.fill", action: -1, tint: 6),
            AppItem(title: "无边记", symbol: "pencil.and.outline", action: 6, tint: 7),
            AppItem(title: "天气", symbol: "sun.max.fill", action: 2, tint: 15),
            AppItem(title: "时钟", symbol: "clock.fill", action: 1, tint: 16),
            AppItem(title: "Safari 浏览器", symbol: "safari.fill", action: -1, tint: 10, inDock: true),
            AppItem(title: "邮件", symbol: "envelope.fill", action: -1, tint: 11, inDock: true),
            AppItem(title: "音乐", symbol: "music.note", action: -1, tint: 12, inDock: true),
            AppItem(title: "日历", symbol: "calendar", action: 0, tint: 13, inDock: true),
            AppItem(title: "照片", symbol: "photo.on.rectangle.angled", action: 4, tint: 9, inDock: true),
            AppItem(title: "通讯录", symbol: "person.crop.circle.fill", action: -1, tint: 14, inDock: true),
            AppItem(title: "设置", symbol: "gearshape.fill", action: 9, tint: 8, inDock: true),
            AppItem(title: "相机", symbol: "camera.fill", action: -1, tint: 5, inDock: true)
        ]
    }
    static func load() -> Self {
        guard let d = UserDefaults.standard.data(forKey: "layout-v2"), let item = try? JSONDecoder().decode(Self.self, from: d), item.wall.count == 2, item.panels.count == 2, item.wall.allSatisfy({ (0...4).contains($0) }) else { return Self() }
        return item
    }
    func save() { if let data = try? JSONEncoder().encode(self) { UserDefaults.standard.set(data, forKey: "layout-v2") } }
}
func iconURL(_ name: String) -> URL { URL.documentsDirectory.appending(path: URL(fileURLWithPath: name).lastPathComponent) }
let clockColors: [Color] = [Color.white, Color(red: 0.68, green: 0.89, blue: 1.0), Color(red: 0.84, green: 0.76, blue: 1.0), Color(red: 1.0, green: 0.79, blue: 0.88), Color(red: 1.0, green: 0.91, blue: 0.66)]
func fileURL(_ page: Int) -> URL { URL.documentsDirectory.appending(path: "scene-\(page).jpg") }
func photo(_ page: Int) -> UIImage? { UIImage(contentsOfFile: fileURL(page).path) }
struct SceneImage: View {
    let id: Int
    let custom: UIImage?
    var body: some View {
        GeometryReader { g in
            let img = id == 4 ? custom : UIImage(named: "wall\(id).jpg")
            Image(uiImage: img ?? UIImage())
                .resizable()
                .scaledToFill()
                .frame(width: g.size.width, height: g.size.height)
                .clipped()
        }
    }
}
struct Destination: Identifiable { let id: Int }
struct Studio: View {
    @State var layout = LayoutData.load()
    @State var images: [UIImage?] = [photo(0), photo(1)]
    @State var home = false
    @State var sheet: Destination?
    @State var end = 0.0
    @State var editingLock = false
    @State var customName = ""
    @Environment(\.accessibilityReduceMotion) var reduce
    var page: Int { home ? 1 : 0 }
    func open(_ id: Int) { sheet = Destination(id: id) }
    func switchScene() { withAnimation(reduce ? nil : .smooth(duration: 0.5)) { home.toggle() } }
    func launch(_ item: AppItem) {
        if (0...9).contains(item.action) { open(item.action) }
        else { customName = item.title; open(-1) }
    }
    func openWidget(_ item: WidgetItem) {
        if item.kind < 10 { open(item.kind) }
        else { customName = item.title; open(-1) }
    }
    var body: some View {
        ZStack {
            SceneImage(id: layout.wall[page], custom: images[page]).id(page).ignoresSafeArea()
            Color.black.opacity(layout.shade).ignoresSafeArea()
            TimelineView(.periodic(from: .now, by: 1)) { tick in
                GeometryReader { g in
                    if home {
                        desktop(tick.date, size: g.size).transition(.move(edge: .bottom).combined(with: .opacity))
                    } else {
                        cover(tick.date, size: g.size).transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            }
        }
        .foregroundStyle(.white)
        .onChange(of: layout) { _, next in next.save() }
        .fullScreenCover(isPresented: $editingLock) { LockEditor(layout: $layout, images: $images, onDone: { editingLock = false }) }
        .sheet(item: $sheet) { dest in
            NavigationStack {
                Group {
                    if dest.id == -1 { CustomApp(title: customName) }
                    else if dest.id == 9 { Editor(layout: $layout, images: $images, page: page) }
                    else { Mini(id: dest.id, layout: $layout, end: $end) }
                }
                .navigationTitle(dest.id == -1 ? customName : (dest.id == 9 ? "布置" : titles[dest.id]))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { sheet = nil } } }
            }.presentationDragIndicator(.visible)
        }
    }
    func cover(_ date: Date, size: CGSize) -> some View {
        let landscape = size.width > 700
        let fontSize = min(size.height * (landscape ? 0.28 : 0.23), landscape ? 228 : 168) * layout.clockSize
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Text(stamp(date, "M月d日 EEE") + (layout.lunar ? " · " + lunarDate(date) : ""))
                        .font(.system(size: landscape ? 20 : 16, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .shadow(color: .black.opacity(0.18), radius: 8, y: 2)
                    ClockFace(date: date, layout: layout, size: fontSize).padding(.top, 0)
                }.frame(maxWidth: .infinity).padding(.top, landscape ? 24 : 30)
                if !landscape && !layout.panels[0].isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(layout.panels[0]) { item in
                                Button { openWidget(item) } label: { LockWidgetCard(item: item, date: date, end: end) }
                                    .buttonStyle(.plain).frame(width: 158, height: 78)
                            }
                        }.padding(.horizontal, 22)
                    }.scrollIndicators(.hidden).padding(.top, 16)
                }
                Spacer(minLength: 12)
                Button(action: switchScene) {
                    VStack(spacing: 3) {
                        Image(systemName: "chevron.up").font(.system(size: 15, weight: .semibold))
                        Text("向上轻扫进入").font(.system(size: 12, weight: .medium)).opacity(0.8)
                    }
                    .foregroundStyle(.white).padding(.horizontal, 22).padding(.vertical, 8)
                    .glassEffect(.regular.interactive(), in: .capsule)
                }.buttonStyle(.plain).accessibilityLabel("进入桌面").padding(.bottom, landscape ? 18 : 26)
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            if landscape && !layout.panels[0].isEmpty {
                ScrollView {
                    VStack(spacing: 11) {
                        ForEach(layout.panels[0]) { item in
                            Button { openWidget(item) } label: { LockWidgetCard(item: item, date: date, end: end) }
                                .buttonStyle(.plain).frame(width: 178, height: 80)
                        }
                    }.padding(.vertical, 5)
                }.scrollIndicators(.hidden).frame(width: 182)
                    .padding(.leading, 22).padding(.top, 122).padding(.bottom, 100)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.55) { editingLock = true }
        .simultaneousGesture(DragGesture(minimumDistance: 40).onEnded { value in
            if value.translation.height < -55 { switchScene() }
        })
    }
    func desktop(_ date: Date, size: CGSize) -> some View {
        let landscape = size.width > 760
        let maxW = min(size.width - (landscape ? 92 : 44), 1180)
        let widgetColumns = Array(repeating: GridItem(.flexible(), spacing: landscape ? 18 : 14), count: landscape ? 3 : 2)
        let appColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: landscape ? 6 : 4)
        let dockApps = Array(layout.apps.filter(\.inDock).prefix(12))
        let dockWidth = min(maxW, max(300, CGFloat(dockApps.count) * 126 + 36))
        return VStack(spacing: 0) {
            ScrollView(.vertical) {
                VStack(spacing: landscape ? 25 : 19) {
                    if !layout.panels[1].isEmpty {
                        LazyVGrid(columns: widgetColumns, spacing: 16) {
                            ForEach(layout.panels[1]) { item in
                                panel(item, date, landscape: landscape).frame(height: landscape ? 190 : 150)
                            }
                        }.frame(maxWidth: maxW)
                    }
                    LazyVGrid(columns: appColumns, spacing: landscape ? 22 : 18) {
                        ForEach(layout.apps.filter { !$0.inDock }) { item in tile(item) }
                    }.frame(maxWidth: landscape ? 1080 : maxW)
                }.frame(maxWidth: .infinity).padding(.top, landscape ? 18 : 24).padding(.bottom, 12)
            }.scrollIndicators(.hidden)
            HStack(spacing: 7) {
                ForEach(0..<3, id: \.self) { i in
                    Circle().fill(.white.opacity(i == 0 ? 0.95 : 0.42)).frame(width: 7, height: 7)
                }
            }.shadow(color: .black.opacity(0.25), radius: 3, y: 1).padding(.bottom, 10)
            if !dockApps.isEmpty {
                dockBar(dockApps, width: dockWidth)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.55) { open(9) }
    }
    func tile(_ item: AppItem) -> some View {
        Button { launch(item) } label: {
            VStack(spacing: 6) {
                AppGlyph(item: item, style: layout.ink, size: 68)
                if layout.labels {
                    Text(item.title).font(.system(size: 12.5, weight: .regular))
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .shadow(color: .black.opacity(0.4), radius: 4, y: 1)
                }
            }.frame(maxWidth: .infinity)
        }.buttonStyle(.plain).accessibilityLabel(item.title)
    }
    func dockBar(_ apps: [AppItem], width: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(apps) { item in
                Button { launch(item) } label: { AppGlyph(item: item, style: layout.ink, size: 62) }
                    .buttonStyle(.plain).frame(maxWidth: .infinity).accessibilityLabel(item.title)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12).frame(width: width)
        .glassEffect(.regular.tint(.white.opacity(0.08)), in: .rect(cornerRadius: 36))
        .overlay { RoundedRectangle(cornerRadius: 36, style: .continuous).stroke(.white.opacity(0.18), lineWidth: 0.8) }
        .shadow(color: .black.opacity(0.16), radius: 22, y: 10)
        .padding(.bottom, 12)
    }
    func panel(_ item: WidgetItem, _ date: Date, landscape: Bool) -> some View {
        let accent = hues[max(0, min(hues.count - 1, item.tint))]
        return Button { openWidget(item) } label: {
            Group {
                if item.kind == 4 {
                    ZStack(alignment: .bottomLeading) {
                        SceneImage(id: layout.wall[1], custom: images[1])
                        LinearGradient(colors: [.black.opacity(0.02), .black.opacity(0.62)], startPoint: .center, endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.system(size: landscape ? 18 : 15, weight: .semibold))
                            Text(widgetSubtitle(item, date)).font(.caption2).opacity(0.85)
                        }.padding(landscape ? 18 : 13)
                    }.clipShape(RoundedRectangle(cornerRadius: 27, style: .continuous))
                } else {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Image(systemName: item.symbol).font(.system(size: 12, weight: .semibold))
                            Text(item.title).font(.system(size: landscape ? 13 : 11, weight: .semibold))
                            Spacer()
                            Image(systemName: "sparkles").font(.system(size: 11)).opacity(0.55)
                        }.foregroundStyle(.white.opacity(0.9))
                        Spacer(minLength: 4)
                        Text(widgetPrimary(item, date, end)).font(.system(size: landscape ? 34 : 26, weight: .regular, design: .rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
                        Text(widgetSubtitle(item, date)).font(.system(size: landscape ? 12 : 10)).opacity(0.7).lineLimit(1)
                    }.padding(landscape ? 18 : 14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassEffect(.regular.tint(item.kind == 4 ? .clear : accent.opacity(0.12)), in: .rect(cornerRadius: 27))
        }.buttonStyle(.plain).accessibilityLabel(item.title)
    }
}
