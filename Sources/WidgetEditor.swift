import SwiftUI

struct WidgetEditor: View {
    @Binding var layout: LayoutData
    @State var page: Int
    @State private var draft: WidgetItem?
    init(layout: Binding<LayoutData>, page: Int = 0) {
        _layout = layout
        _page = State(initialValue: page)
    }
    var body: some View {
        List {
            Section {
                Menu {
                    Button("自定义文字", systemImage: "textformat") {
                        draft = WidgetItem(kind: 10, title: "随笔", text: "你好，星屿")
                    }
                    ForEach(widgets, id: \.self) { i in
                        Button(titles[i], systemImage: glyphs[i]) {
                            draft = WidgetItem(kind: i, title: titles[i], symbol: glyphs[i], tint: i)
                        }
                    }
                } label: { Label("添加小组件", systemImage: "plus.circle.fill") }
                EditButton()
            }
            Section {
                ForEach(layout.panels[page]) { widget in
                    Button { draft = widget } label: {
                        HStack {
                            Image(systemName: widget.symbol).font(.title2).foregroundStyle(hues[widget.tint])
                                .frame(width: 44, height: 44).glassEffect(in: .rect(cornerRadius: 14))
                            VStack(alignment: .leading) {
                                Text(widget.title).font(.headline)
                                Text(widget.kind == 10 ? widget.text : titles[widget.kind]).font(.caption).opacity(0.7)
                            }.lineLimit(1)
                            Spacer()
                            Image(systemName: "pencil")
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
                .onMove { layout.panels[page].move(fromOffsets: $0, toOffset: $1) }
                .onDelete { layout.panels[page].remove(atOffsets: $0) }
            } footer: { Text("点按修改内容，左滑删除，进入编辑后可拖动排序。天气为示例，月相为估算值。") }
        }
        .navigationTitle(page == 0 ? "锁屏小组件" : "桌面小组件")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { widget in
            IslandWidgetForm(item: widget) { value in
                if let i = layout.panels[page].firstIndex(where: { $0.id == value.id }) {
                    layout.panels[page][i] = value
                } else { layout.panels[page].append(value) }
            }
        }
    }
}

struct IslandPanelPreview: View {
    let item: WidgetItem
    let date: Date
    private var value: String {
        switch item.kind {
        case 0: return stamp(date, "d日 EEE")
        case 1: return stamp(date, "HH:mm")
        case 2: return "22°  晴"
        case 5: return "25:00"
        case 8: return phase(date)
        default: return item.text
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Label(item.title, systemImage: item.symbol).font(.caption.weight(.medium))
            Text(value).font(.system(size: 24, weight: .light, design: .rounded)).minimumScaleFactor(0.6)
            Text(item.detail.isEmpty ? hint : item.detail).font(.caption2).opacity(0.7)
        }.lineLimit(1).frame(maxWidth: .infinity, alignment: .leading).padding(18).frame(height: 112)
            .glassEffect(.regular.tint(hues[item.tint].opacity(0.1)), in: .rect(cornerRadius: 26))
    }
    private var hint: String {
        switch item.kind {
        case 0: return stamp(date, "yyyy年M月")
        case 1: return "设备本地时间"
        case 2: return "示例天气 · 非实况"
        case 5: return "专注计时预览"
        case 8: return "月相估算"
        default: return "自定义组件"
        }
    }
}

private struct IslandWidgetForm: View {
    @State var item: WidgetItem
    let save: (WidgetItem) -> Void
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                IslandPanelPreview(item: item, date: .now)
                Section("内容") {
                    TextField("小组件名称", text: $item.title)
                    if item.kind == 10 { TextField("主要文字", text: $item.text) }
                    TextField("补充说明（选填）", text: $item.detail)
                }
                IslandSymbolPicker(symbol: $item.symbol, tint: $item.tint)
            }
            .navigationTitle("编辑小组件").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { save(item); dismiss() }
                        .disabled(item.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (item.kind == 10 && item.text.isEmpty))
                }
            }
        }
    }
}
