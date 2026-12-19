import SwiftUI

struct ClockFace: View {
    let date: Date
    let layout: LayoutData
    let size: Double
    var color: Color { clockColors[max(0, min(4, layout.clockTint))] }
    var face: Text {
        Text(stamp(date, "HH:mm"))
            .font(.system(size: size, weight: layout.font == 1 ? .semibold : .thin, design: layout.font == 2 ? .serif : .rounded))
            .monospacedDigit()
    }
    var body: some View {
        ZStack {
            if layout.clockGlass {
                face.foregroundStyle(.white.opacity(0.001))
                    .overlay {
                        Rectangle().fill(.clear)
                            .glassEffect(.regular.tint(color.opacity(0.19)), in: .rect(cornerRadius: 0))
                            .mask(face)
                            .blendMode(.screen)
                    }
                    .opacity(0.9)
            }
            face
                .foregroundStyle(LinearGradient(stops: [
                    .init(color: color.opacity(0.98), location: 0.0),
                    .init(color: color.opacity(0.68), location: 0.40),
                    .init(color: color.opacity(0.98), location: 0.52),
                    .init(color: color.opacity(0.55), location: 0.82),
                    .init(color: color.opacity(0.90), location: 1.0)
                ], startPoint: .top, endPoint: .bottom))
                .shadow(color: .white.opacity(layout.clockGlass ? 0.72 : 0.28), radius: 0.8, x: -0.8, y: -0.8)
                .shadow(color: color.opacity(layout.clockGlass ? 0.55 : 0.25), radius: layout.clockGlass ? 11 : 4, y: 0)
                .shadow(color: .black.opacity(0.24), radius: 10, y: 5)
        }
        .tracking(-3).lineLimit(1).minimumScaleFactor(0.6)
        .accessibilityLabel("时间 " + stamp(date, "HH:mm"))
    }
}
struct AppGlyph: View {
    let item: AppItem
    let style: Int
    var size: CGFloat = 66
    @State private var image: UIImage?
    private var tint: Color { hues[max(0, min(hues.count - 1, item.tint))] }
    private var palette: [Color] { iconPalettes[max(0, min(iconPalettes.count - 1, item.tint))] }
    private var radius: CGFloat { size * 0.225 }
    private var symbol: String { UIImage(systemName: item.symbol) == nil ? "app.fill" : item.symbol }
    private var glyphColor: Color {
        if item.tint == 7 { return .black.opacity(0.78) }
        if item.tint == 2 { return .black.opacity(0.82) }
        if item.tint == 13 { return .black }
        return .white
    }
    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 0.5))
                    .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
            } else if item.tint == 13 && item.symbol == "calendar" && style != 1 {
                VStack(spacing: 0) {
                    Text(stamp(.now, "EEE")).font(.system(size: size * 0.18, weight: .semibold)).foregroundStyle(.red)
                    Text(stamp(.now, "d")).font(.system(size: size * 0.49, weight: .regular, design: .rounded)).foregroundStyle(.black)
                }
                .frame(width: size, height: size)
                .background(LinearGradient(colors: palette, startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.28), lineWidth: 0.5))
                .shadow(color: .black.opacity(0.16), radius: 5, y: 3)
            } else if style == 0 {
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(LinearGradient(colors: palette, startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: symbol)
                        .symbolRenderingMode(item.tint == 2 ? .multicolor : .hierarchical)
                        .font(.system(size: size * 0.46, weight: .medium))
                        .foregroundStyle(glyphColor)
                }
                .frame(width: size, height: size)
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.20), lineWidth: 0.5))
                .shadow(color: .black.opacity(0.16), radius: 5, y: 3)
            } else if style == 1 {
                Image(systemName: symbol).symbolRenderingMode(.hierarchical)
                    .font(.system(size: size * 0.45, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: size, height: size)
                    .glassEffect(.regular.tint(palette[0].opacity(0.42)).interactive(), in: .rect(cornerRadius: radius))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous).fill(.black.opacity(0.34))
                    RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(.white.opacity(0.20), lineWidth: 0.7)
                    Image(systemName: symbol).symbolRenderingMode(.hierarchical)
                        .font(.system(size: size * 0.44, weight: .medium))
                        .foregroundStyle(tint)
                }
                .frame(width: size, height: size)
            }
        }
        .task(id: item.photo) { image = item.photo.flatMap { UIImage(contentsOfFile: iconURL($0).path) } }
        .accessibilityLabel(item.title)
    }
}
struct LockWidgetCard: View {
    let item: WidgetItem
    let date: Date
    let end: Double
    private var accent: Color { hues[max(0, min(hues.count - 1, item.tint))] }
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Image(systemName: item.symbol).font(.system(size: 11, weight: .semibold)).foregroundStyle(accent)
                Text(item.title).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            }
            Text(widgetPrimary(item, date, end)).font(.system(size: 20, weight: .medium, design: .rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.58)
            Text(widgetSubtitle(item, date)).font(.system(size: 9.5)).opacity(0.7).lineLimit(1)
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .glassEffect(.regular.tint(accent.opacity(0.10)), in: .rect(cornerRadius: 22))
    }
}
struct CustomApp: View {
    let title: String
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "app.dashed").font(.system(size: 62, weight: .light)).foregroundStyle(.secondary)
            Text(title).font(.largeTitle.bold())
            Text("演示页面").font(.headline).foregroundStyle(.secondary)
            Text("此图标用于模拟桌面布局。可在“布置”中更改名称、符号或照片，也可以把它关联到内置工具。").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 34)
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
