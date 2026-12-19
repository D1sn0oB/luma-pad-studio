import SwiftUI
import PhotosUI

@main struct Luma: App {
    var body: some Scene {
        WindowGroup { Studio().environment(\.locale, Locale(identifier:"zh_CN")).preferredColorScheme(.dark) }
    }
}
let names = ["暮山", "青屿", "晚霞", "深蓝"]
let titles = ["日历", "时钟", "天气", "呼吸", "风景", "专注", "骰子", "色彩", "星月", "布置"]
let glyphs = ["calendar", "clock.fill", "cloud.sun.fill", "wind", "mountain.2.fill", "timer", "die.face.5.fill", "paintpalette.fill", "moon.stars.fill", "slider.horizontal.3"]
let hues: [Color] = [.red,.indigo,.cyan,.mint,.teal,.orange,.purple,.pink,.blue,.gray]
let widgets = [0,1,2,5,8]
let zh = Locale(identifier:"zh_CN")
func stamp(_ date:Date,_ format:String, zone:String? = nil) -> String {
    let f = DateFormatter(); f.locale = zh; f.dateFormat = format
    if let zone { f.timeZone = TimeZone(identifier:zone) }
    return f.string(from:date)
}
func phase(_ date:Date)->String {
    let cycles = (date.timeIntervalSince1970 - 947182440)/2551442.9
    let i = Int(((cycles-floor(cycles))*8).rounded()) % 8
    return ["新月","蛾眉月","上弦月","盈凸月","满月","亏凸月","下弦月","残月"][i]
}
func remaining(_ end:Double, _ date:Date) -> String {
    if end == 0 { return "25:00" }
    let n = max(0, Int(ceil(end-date.timeIntervalSince1970)))
    return n == 0 ? "已完成" : String(format:"%02d:%02d",n/60,n%60)
}
struct AppItem: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var title:String
    var symbol:String
    var action:Int = -1
    var photo:String? = nil
    var tint = 0
}
struct WidgetItem: Codable, Identifiable, Equatable {
    var id = UUID().uuidString
    var kind:Int
    var title:String
    var text = ""
    var detail = ""
    var symbol = "sparkles"
    var tint = 0
    static func preset(_ kind:Int) -> Self { WidgetItem(kind:kind,title:titles[kind],symbol:glyphs[kind],tint:kind) }
}
struct LayoutData: Codable, Equatable {
    var wall = [0,1]
    var panels = [[WidgetItem.preset(2),WidgetItem.preset(8)],[WidgetItem.preset(0),WidgetItem.preset(2),WidgetItem.preset(5)]]
    var apps = (0...9).map { AppItem(title:titles[$0],symbol:glyphs[$0],action:$0,tint:$0) }
    var ink = 0
    var font = 0
    var labels = true
    var shade = 0.1
    var clockSize = 1.0
    var clockTint = 0
    var lunar = true
    var clockGlass = true
    static func load() -> Self {
        guard let d = UserDefaults.standard.data(forKey:"layout-v1"),let item = try? JSONDecoder().decode(Self.self,from:d),item.wall.count == 2,item.panels.count == 2,item.wall.allSatisfy({(0...4).contains($0)}) else { return Self() }
        return item
    }
    func save() { if let data = try? JSONEncoder().encode(self) { UserDefaults.standard.set(data,forKey:"layout-v1") } }
}
func iconURL(_ name:String) -> URL { URL.documentsDirectory.appending(path:URL(fileURLWithPath:name).lastPathComponent) }
let clockColors:[Color] = [.white,Color(red:0.65,green:0.8,blue:1),Color(red:0.79,green:0.7,blue:1),Color(red:1,green:0.72,blue:0.83),Color(red:1,green:0.88,blue:0.62)]
func lunarDate(_ date:Date)->String {
    let calendar = Calendar(identifier:.chinese)
    let d = calendar.component(.day,from:date)
    let m = calendar.component(.month,from:date)
    let months = ["正月","二月","三月","四月","五月","六月","七月","八月","九月","十月","冬月","腊月"]
    let days = ["初一","初二","初三","初四","初五","初六","初七","初八","初九","初十","十一","十二","十三","十四","十五","十六","十七","十八","十九","二十","廿一","廿二","廿三","廿四","廿五","廿六","廿七","廿八","廿九","三十"]
    return months[max(0,min(11,m-1))]+days[max(0,min(29,d-1))]
}
func fileURL(_ page:Int) -> URL { URL.documentsDirectory.appending(path:"scene-\(page).jpg") }
func photo(_ page:Int) -> UIImage? { UIImage(contentsOfFile:fileURL(page).path) }
struct SceneImage: View {
    let id:Int
    let custom:UIImage?
    var body: some View {
        GeometryReader { g in
            let img = id == 4 ? custom : UIImage(named:"wall\(id).jpg")
            Image(uiImage:img ?? UIImage()).resizable().scaledToFill().frame(width:g.size.width,height:g.size.height).clipped()
        }
    }
}
struct Destination: Identifiable { let id:Int }
struct Studio: View {
    @State var layout = LayoutData.load()
    @State var images:[UIImage?] = [photo(0),photo(1)]
    @State var home = false
    @State var sheet:Destination?
    @State var end = 0.0
    @State var editingLock = false
    @State var customName = ""
    @Environment(\.accessibilityReduceMotion) var reduce
    var page:Int { home ? 1 : 0 }
    func open(_ id:Int) { sheet = Destination(id:id) }
    func switchScene() { withAnimation(reduce ? nil : .smooth(duration:0.52)) { home.toggle() } }
    var body: some View {
        ZStack {
            SceneImage(id:layout.wall[page],custom:images[page]).id(page).ignoresSafeArea()
            Color.black.opacity(layout.shade).ignoresSafeArea()
            GeometryReader { g in
                VStack(spacing:0) {
                    HStack {
                        Label("星屿  ·  桌面模拟", systemImage:"sparkle").font(.subheadline.bold()).padding(.horizontal,15).frame(height:40).glassEffect()
                        Spacer()
                        Button { if home { open(9) } else { editingLock = true } } label: { Label("布置",systemImage:"slider.horizontal.3").padding(4) }.buttonStyle(.glass)
                    }.padding(.horizontal,20).padding(.top,10)
                    TimelineView(.periodic(from:.now,by:1)) { tick in
                        if home {
                            desktop(g.size,tick.date).transition(.scale(scale:1.1).combined(with:.opacity))
                        } else {
                            cover(g.size,tick.date).transition(.move(edge:.top).combined(with:.opacity))
                        }
                    }
                }
            }
        }
        .foregroundStyle(.white)
        .onChange(of:layout) { _,next in next.save() }
        .fullScreenCover(isPresented:$editingLock) { LockEditor(layout:$layout,images:$images,onDone:{ editingLock = false }) }
        .sheet(item:$sheet) { dest in
            NavigationStack {
                Group {
                    if dest.id == -1 { CustomApp(title:customName) }
                    else if dest.id == 9 { Editor(layout:$layout,images:$images,page:page) }
                    else { Mini(id:dest.id,layout:$layout,end:$end) }
                }.navigationTitle(dest.id == -1 ? customName : titles[dest.id]).navigationBarTitleDisplayMode(.inline)
                 .toolbar { ToolbarItem(placement:.confirmationAction) { Button("完成") { sheet = nil } } }
            }.presentationDragIndicator(.visible)
        }
    }
    func cover(_ size:CGSize,_ date:Date) -> some View {
        ZStack(alignment:.top) {
            VStack(spacing:0) {
                HStack { Spacer(minLength:size.width > 740 ? 185 : 0)
                    VStack(spacing:0) {
                        Text(stamp(date,"M月d日 EEEE")+(layout.lunar ? " · "+lunarDate(date) : "")).font(.system(size:size.width > 740 ? 22 : 16,weight:.medium)).lineLimit(1).minimumScaleFactor(0.65)
                        ClockFace(date:date,layout:layout,size:min(size.width * (size.width > 740 ? 0.20 : 0.24),195)*layout.clockSize)
                    }.frame(maxWidth:.infinity)
                    Spacer(minLength:size.width > 740 ? 185 : 0)
                }.padding(.top,28)
                if size.width <= 740 {
                    ScrollView(.horizontal) {
                        HStack(spacing:10) { ForEach(layout.panels[0]) { item in panel(item,date,small:true) } }.padding(.horizontal,22)
                    }.scrollIndicators(.hidden).padding(.top,14)
                }
                Spacer(minLength:10)
                VStack(spacing:14) {
                    Text("独立模拟场景 · 无密码输入").font(.caption).opacity(0.7)
                    Button(action:switchScene) {
                        Label("进入桌面",systemImage:"chevron.up").font(.headline).padding(.horizontal,32).padding(.vertical,12)
                    }.buttonStyle(.glassProminent).tint(.white.opacity(0.2))
                    Text("向上轻扫也可进入 · 长按空白处编辑").font(.caption2).opacity(0.6)
                }.padding(.bottom,28)
            }
            if size.width > 740 && !layout.panels[0].isEmpty {
                HStack {
                    ScrollView {
                        VStack(spacing:12) { ForEach(layout.panels[0]) { item in panel(item,date,small:true) } }.padding(8)
                    }.scrollIndicators(.hidden).frame(width:185)
                    Spacer()
                }.padding(.leading,22).padding(.top,65).padding(.bottom,145)
            }
        }.frame(maxWidth:.infinity,maxHeight:.infinity).contentShape(Rectangle())
        .onLongPressGesture { editingLock = true }
        .simultaneousGesture(DragGesture(minimumDistance:50).onEnded { value in if value.translation.height < -60 { switchScene() } })
    }
    func desktop(_ size:CGSize,_ date:Date) -> some View {
        VStack(spacing:0) {
            ScrollView {
                VStack(alignment:.leading,spacing:30) {
                    HStack(alignment:.bottom) {
                        VStack(alignment:.leading,spacing:6) {
                            Text("你的星屿").font(.system(size:32,weight:.light,design:.rounded))
                            Text(stamp(date,"M月d日 EEEE")).font(.subheadline).opacity(0.7)
                        }
                        Spacer()
                        Text(stamp(date,"HH:mm")).font(.system(size:35,weight:.thin,design:.rounded)).monospacedDigit()
                    }
                    if !layout.panels[1].isEmpty {
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:175,maximum:270),spacing:14)],alignment:.leading,spacing:14) {
                            ForEach(layout.panels[1]) { item in panel(item,date,small:false) }
                        }
                    }
                    LazyVGrid(columns:[GridItem(.adaptive(minimum:82,maximum:120),spacing:22)],spacing:25) {
                        ForEach(layout.apps) { item in tile(item) }
                    }
                }.padding(.horizontal,size.width > 720 ? 60 : 26).padding(.top,32).padding(.bottom,28)
            }.scrollIndicators(.hidden)
            GlassEffectContainer(spacing:15) {
                HStack(spacing:12) {
                    Button(action:switchScene) { Image(systemName:"lock.open.fill").font(.title3).frame(width:54,height:54) }.buttonStyle(.plain).glassEffect(.regular.interactive(),in:.rect(cornerRadius:18)).accessibilityLabel("返回模拟锁屏")
                    Rectangle().fill(.white.opacity(0.2)).frame(width:1,height:28)
                    ForEach([0,5,9],id:\.self) { id in
                        Button { open(id) } label: { Image(systemName:glyphs[id]).font(.title3).frame(width:54,height:54) }.buttonStyle(.plain).glassEffect(.regular.interactive(),in:.rect(cornerRadius:18)).accessibilityLabel(titles[id])
                    }
                }.padding(10).glassEffect(.regular,in:.rect(cornerRadius:28))
            }.padding(.top,8).padding(.bottom,12)
            Text("星屿 · 独立界面模拟").font(.system(size:10)).foregroundStyle(.white.opacity(0.55)).padding(.bottom,9)
        }
    }
    func tile(_ item:AppItem) -> some View {
        Button {
            if (0...9).contains(item.action) { open(item.action) }
            else { customName = item.title; open(-1) }
        } label: {
            VStack(spacing:8) {
                AppGlyph(item:item,style:layout.ink)
                if layout.labels { Text(item.title).font(.caption).lineLimit(1).shadow(color:.black.opacity(0.3),radius:5,y:2) }
            }.frame(maxWidth:.infinity)
        }.buttonStyle(.plain).accessibilityLabel(item.title)
    }
    func panel(_ item:WidgetItem,_ date:Date,small:Bool) -> some View {
        Button {
            if item.kind < 10 { open(item.kind) }
            else { customName = item.title; open(-1) }
        } label: {
            VStack(alignment:.leading,spacing:7) {
                Label(item.title,systemImage:item.symbol).font(.caption.weight(.medium)).opacity(0.8)
                Text(item.kind == 10 ? item.text : panelMain(item.kind,date)).font(.system(size:small ? 24 : 29,weight:.light,design:.rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                Text(item.detail.isEmpty ? (item.kind == 10 ? "自定义组件" : panelSub(item.kind,date)) : item.detail).font(.caption2).opacity(0.65).lineLimit(1)
            }.frame(maxWidth:.infinity,alignment:.leading).padding(18)
                .frame(width:small ? 165 : nil,height:small ? 112 : 132)
                .glassEffect(.regular.tint(hues[max(0,min(9,item.tint))].opacity(0.1)).interactive(),in:.rect(cornerRadius:26))
        }.buttonStyle(.plain)
    }
    func panelMain(_ id:Int,_ date:Date)->String {
        switch id {
        case 0:return stamp(date,"d日 EEE")
        case 1:return stamp(date,"HH:mm")
        case 2:return "22°  晴"
        case 5:return remaining(end,date)
        default:return phase(date)
        }
    }
    func panelSub(_ id:Int,_ date:Date)->String {
        switch id {
        case 0:return stamp(date,"yyyy年M月")
        case 1:return "设备本地时间"
        case 2:return "示例天气 · 非实况"
        case 5:return "给自己一段专注时间"
        default:return "月相估算 · 抬头看看天空"
        }
    }
}
