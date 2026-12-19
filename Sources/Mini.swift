import SwiftUI

struct Mini: View {
    let id:Int
    @Binding var layout:LayoutData
    @Binding var end:Double
    @State var selected = Date.now
    @State var die = 5
    @State var duration = 25
    @Environment(\.dismiss) var dismiss
    var body: some View {
        ScrollView {
            VStack(spacing:25) {
                switch id {
                case 0: calendar
                case 1: clocks
                case 2: weather
                case 3: breathing
                case 4: scenes
                case 5: focus
                case 6: dice
                case 7: colors
                default: moon
                }
            }.padding(26).frame(maxWidth:650).frame(maxWidth:.infinity)
        }.background(Color(.systemGroupedBackground))
    }
    var calendar: some View {
        VStack(spacing:25) {
            Text(stamp(selected,"M月d日 EEEE")).font(.title2)
            DatePicker("日期",selection:$selected,displayedComponents:.date).datePickerStyle(.graphical)
            Text("点选日期浏览日历").font(.footnote).foregroundStyle(.secondary)
        }
    }
    var clocks: some View {
        TimelineView(.periodic(from:.now,by:1)) { tick in
            VStack(spacing:18) {
                ForEach(["Asia/Shanghai","Asia/Tokyo","Europe/London","America/New_York"],id:\.self) { zone in
                    HStack {
                        Text(["Asia/Shanghai":"北京","Asia/Tokyo":"东京","Europe/London":"伦敦","America/New_York":"纽约"][zone] ?? zone).font(.title3)
                        Spacer()
                        VStack(alignment:.trailing) {
                            Text(stamp(tick.date,"HH:mm:ss",zone:zone)).font(.system(size:32,weight:.light,design:.rounded)).monospacedDigit()
                            Text(stamp(tick.date,"M月d日",zone:zone)).font(.caption).foregroundStyle(.secondary)
                        }
                    }.padding(18).glassEffect(in:.rect(cornerRadius:20))
                }
            }
        }
    }
    var weather: some View {
        VStack(spacing:20) {
            Text("示例天气").font(.headline).foregroundStyle(.secondary)
            Image(systemName:"sun.max.fill").symbolRenderingMode(.multicolor).font(.system(size:70)).padding(.top,20)
            Text("22°").font(.system(size:92,weight:.ultraLight,design:.rounded))
            Text("晴朗  ·  成都").font(.title3)
            HStack(spacing:30) {
                Label("体感 23°",systemImage:"thermometer.medium")
                Label("微风",systemImage:"wind")
            }.font(.subheadline).padding(22).glassEffect(in:.rect(cornerRadius:22))
            Text("所有数值均为设计示例。未接入天气服务，也不申请定位权限。").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
    var breathing: some View {
        TimelineView(.animation(minimumInterval:1.0/30)) { tick in
            let t = tick.date.timeIntervalSince1970.truncatingRemainder(dividingBy:10)
            let scale = 0.72 + 0.28 * (1-cos(t / 10 * .pi * 2))/2
            VStack(spacing:40) {
                Text("慢慢来").font(.largeTitle.weight(.light))
                ZStack {
                    Circle().fill(.mint.opacity(0.08)).frame(width:270,height:270)
                    Circle().fill(.mint.gradient).frame(width:220,height:220).blur(radius:2).scaleEffect(scale)
                    Text(t < 5 ? "吸气" : "呼气").font(.title.weight(.light)).foregroundStyle(.white)
                }.padding(.vertical,35)
                Text("跟随光晕，五秒吸气，五秒呼气。").font(.subheadline).foregroundStyle(.secondary)
                Text("仅作放松引导，按舒适节奏呼吸。").font(.footnote).foregroundStyle(.secondary)
            }.padding(.vertical,40)
        }
    }
    var scenes: some View {
        VStack(alignment:.leading,spacing:20) {
            Text("换一处风景").font(.largeTitle.weight(.light))
            Text("点击图片即可应用到桌面。锁屏壁纸可在“布置”中单独更换。").font(.subheadline).foregroundStyle(.secondary)
            ForEach(0..<4,id:\.self) { index in
                Button { layout.wall[1] = index; dismiss() } label: {
                    SceneImage(id:index,custom:nil).frame(height:185).clipShape(.rect(cornerRadius:24)).overlay(alignment:.bottomLeading) {
                        Text(names[index]).font(.headline).padding(18).foregroundStyle(.white).shadow(radius:4)
                    }
                }.buttonStyle(.plain)
            }
        }
    }
    var focus: some View {
        TimelineView(.periodic(from:.now,by:1)) { tick in
            VStack(spacing:28) {
                Image(systemName:"hourglass").font(.system(size:46,weight:.ultraLight)).padding(.top,40)
                Text(remaining(end,tick.date)).font(.system(size:70,weight:.thin,design:.rounded)).monospacedDigit().minimumScaleFactor(0.6).lineLimit(1)
                Text("留一小段时间，只做一件事。").font(.subheadline).foregroundStyle(.secondary)
                Picker("时长",selection:$duration) { Text("5 分钟").tag(5);Text("15 分钟").tag(15);Text("25 分钟").tag(25) }.pickerStyle(.segmented)
                HStack(spacing:15) {
                    Button("开始") { end = Date.now.timeIntervalSince1970+Double(duration*60) }.buttonStyle(.glassProminent)
                    Button("重置") { end = 0 }.buttonStyle(.glass)
                }.controlSize(.large)
                Text("可随时返回桌面查看倒计时。结束后不发送通知，也不锁定设备。").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
        }
    }
    var dice: some View {
        VStack(spacing:35) {
            Text("交给一点运气").font(.title.weight(.light)).padding(.top,45)
            Image(systemName:"die.face.\(die).fill").font(.system(size:130)).contentTransition(.symbolEffect(.replace))
            Button("掷一次") { withAnimation { die = Int.random(in:1...6) } }.buttonStyle(.glassProminent).controlSize(.large)
            Text("休闲随机骰子").font(.footnote).foregroundStyle(.secondary)
        }
    }
    var colors: some View {
        let sample = layout.apps.first ?? AppItem(title: "图标", symbol: "sparkles")
        return VStack(alignment: .leading, spacing: 18) {
            Text("图标外观").font(.largeTitle.weight(.light))
            Text("选择一种风格，应用到桌面图标。").font(.subheadline).foregroundStyle(.secondary)
            ForEach(0..<3, id: \.self) { choice in
                Button { layout.ink = choice; dismiss() } label: {
                    HStack(spacing: 15) {
                        ForEach(0..<3, id: \.self) { _ in AppGlyph(item: sample, style: choice, size: 54) }
                        Spacer()
                        Text(["原生彩色", "液态玻璃", "深色简约"][choice]).font(.headline)
                        Image(systemName: "chevron.right").font(.caption).opacity(0.5)
                    }.padding(16).frame(maxWidth: .infinity)
                    .glassEffect(in: .rect(cornerRadius: 22))
                }.buttonStyle(.plain)
            }
        }
    }
    var moon: some View {
        VStack(spacing:30) {
            Image(systemName:"moon.stars.fill").symbolRenderingMode(.multicolor).font(.system(size:90)).padding(.top,50)
            Text(phase(.now)).font(.system(size:45,weight:.light,design:.serif))
            Text(stamp(.now,"yyyy年 M月d日")).font(.headline).foregroundStyle(.secondary)
            Text("月相根据平均朔望周期作粗略估算，仅供桌面装饰，不用于天文观测。").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}
