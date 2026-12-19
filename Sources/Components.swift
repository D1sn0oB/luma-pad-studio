import SwiftUI

struct ClockFace:View {
    let date:Date
    let layout:LayoutData
    let size:Double
    var color:Color { clockColors[max(0,min(4,layout.clockTint))] }
    var face:Text { Text(stamp(date,"HH:mm")).font(.system(size:size,weight:layout.font == 1 ? .semibold : .thin,design:layout.font == 2 ? .serif : .rounded)).monospacedDigit() }
    var body: some View {
        face
            .foregroundStyle(LinearGradient(colors:[color.opacity(0.98),color.opacity(layout.clockGlass ? 0.58 : 0.95),color.opacity(0.94)],startPoint:.topLeading,endPoint:.bottomTrailing))
            .overlay {
                if layout.clockGlass {
                    face.foregroundStyle(.white.opacity(0.05))
                        .glassEffect(.regular.tint(color.opacity(0.18)),in:.rect(cornerRadius:0))
                        .mask(face).blendMode(.screen)
                }
            }
            .shadow(color:color.opacity(0.22),radius:0.7,y:-0.7)
            .shadow(color:.black.opacity(0.15),radius:15,y:5)
            .tracking(-3).lineLimit(1).minimumScaleFactor(0.6)
            .accessibilityLabel("时间 "+stamp(date,"HH:mm"))
    }
}
struct AppGlyph:View {
    let item:AppItem
    let style:Int
    @State private var image:UIImage?
    var tint:Color { hues[max(0,min(9,item.tint))] }
    var body: some View {
        Group {
            if let image {
                Image(uiImage:image).resizable().scaledToFill().frame(width:66,height:66).clipShape(.rect(cornerRadius:21))
                    .overlay(RoundedRectangle(cornerRadius:21).stroke(.white.opacity(0.25),lineWidth:0.5))
            } else {
                Image(systemName:UIImage(systemName:item.symbol) == nil ? "app.fill" : item.symbol).symbolRenderingMode(.hierarchical)
                    .font(.system(size:27,weight:.medium)).foregroundStyle(style == 2 ? tint : .white)
                    .frame(width:66,height:66)
                    .glassEffect(.regular.tint(style == 1 ? tint.opacity(0.5) : .clear).interactive(),in:.rect(cornerRadius:21))
            }
        }.task(id:item.photo) {
            image = item.photo.flatMap { UIImage(contentsOfFile:iconURL($0).path) }
        }
    }
}
struct CustomApp:View {
    let title:String
    var body: some View {
        ContentUnavailableView {
            Label(title,systemImage:"square.stack.3d.up.fill")
        } description: {
            Text("这是你添加的模拟桌面图标。可在布置中修改名称和图片，也可将它关联到星屿的内置工具。")
        }
    }
}
