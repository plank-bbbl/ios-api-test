import ActivityKit
import SwiftUI

struct LiveTemplate: Identifiable {
    let id = UUID()
    var name: String
    var title: String
    var subtitle: String
    var icon: String
    var progress: Double
}

@MainActor
final class LiveActivityManager: ObservableObject {
    @Published var status = "未启动"
    private var activity: Activity<TestActivityAttributes>?

    var enabled: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    func start(_ state: TestActivityAttributes.ContentState) {
        guard enabled else {
            status = "系统未允许实时活动：去设置里打开本 App 的实时活动开关"
            return
        }
        do {
            let content = ActivityContent(state: state, staleDate: nil)
            activity = try Activity.request(
                attributes: TestActivityAttributes(name: state.template),
                content: content,
                pushType: nil
            )
            status = "已启动：\(state.title)，切到桌面或锁屏看灵动岛"
        } catch {
            status = "启动失败：\(error.localizedDescription)"
        }
    }

    func update(_ state: TestActivityAttributes.ContentState) {
        guard let activity else {
            status = "还没有运行中的活动，先启动一个"
            return
        }
        Task {
            await activity.update(ActivityContent(state: state, staleDate: nil))
            status = "已更新：\(state.title) \(Int(state.progress * 100))%"
        }
    }

    func end() {
        guard let activity else {
            status = "没有运行中的活动"
            return
        }
        Task {
            await activity.end(nil, dismissalPolicy: .immediate)
            self.activity = nil
            status = "已结束"
        }
    }
}

struct LiveActivityDemoView: View {
    @StateObject private var manager = LiveActivityManager()
    @State private var customTitle = "我的灵动岛"
    @State private var customSubtitle = "自定义模板演示"
    @State private var customIcon = "star.fill"
    @State private var customProgress = 0.5

    private let presets: [LiveTemplate] = [
        LiveTemplate(name: "计时器", title: "专注计时", subtitle: "还剩 12:30", icon: "timer", progress: 0.35),
        LiveTemplate(name: "进度", title: "下载中", subtitle: "文件 68 MB / 100 MB", icon: "arrow.down.circle.fill", progress: 0.68),
        LiveTemplate(name: "音乐", title: "正在播放", subtitle: "液态玻璃之歌 · PlankHot", icon: "music.note", progress: 0.5),
        LiveTemplate(name: "外卖", title: "骑手已取餐", subtitle: "预计 15 分钟送达", icon: "bicycle", progress: 0.8),
        LiveTemplate(name: "运动", title: "跑步中", subtitle: "3.2 km · 配速 5'30\"", icon: "figure.run", progress: 0.64)
    ]

    private let icons = ["star.fill", "timer", "music.note", "bolt.fill",
                         "heart.fill", "flame.fill", "bicycle", "airplane"]

    var body: some View {
        NavigationStack {
            Form {
                Section("状态") {
                    Text(manager.enabled ? "实时活动：已允许" : "实时活动：未允许（去设置打开）")
                    Text(manager.status).font(.subheadline).foregroundStyle(.secondary)
                }

                Section("演示模板") {
                    ForEach(presets) { preset in
                        HStack {
                            Image(systemName: preset.icon).foregroundStyle(.orange)
                            VStack(alignment: .leading) {
                                Text(preset.name)
                                Text(preset.subtitle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("启动") {
                                manager.start(.init(title: preset.title,
                                                    subtitle: preset.subtitle,
                                                    icon: preset.icon,
                                                    progress: preset.progress,
                                                    template: preset.name))
                            }
                        }
                    }
                }

                Section("自定义模板") {
                    TextField("标题", text: $customTitle)
                    TextField("副标题", text: $customSubtitle)
                    Picker("图标", selection: $customIcon) {
                        ForEach(icons, id: \.self) { icon in
                            Label(icon, systemImage: icon).tag(icon)
                        }
                    }
                    VStack(alignment: .leading) {
                        Text("进度 \(Int(customProgress * 100))%")
                        Slider(value: $customProgress)
                    }
                    HStack(spacing: 12) {
                        Button("启动自定义") { manager.start(customState) }
                        Button("更新") { manager.update(customState) }
                    }
                }

                Section {
                    Button("结束灵动岛", role: .destructive) { manager.end() }
                } footer: {
                    Text("灵动岛只在支持的 iPhone（iPhone 14 Pro 及以后）上显示；其它机型在锁屏显示实时活动。启动后切到桌面或锁屏查看，长按灵动岛看展开样式。")
                }
            }
            .navigationTitle("灵动岛专区")
        }
    }

    private var customState: TestActivityAttributes.ContentState {
        .init(title: customTitle, subtitle: customSubtitle,
              icon: customIcon, progress: customProgress, template: "自定义")
    }
}
