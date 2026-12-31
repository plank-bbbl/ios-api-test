import SwiftUI

struct GlassDemoView: View {
    @State private var tinted = true
    @State private var sliderValue = 0.6
    @State private var isOn = true

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.orange, .pink, .purple, .blue],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        Text("原生 Liquid Glass")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                        Text("iOS 26+ 使用 glassEffect / GlassEffectContainer 真 API，低版本自动降级为毛玻璃材质。滚动时玻璃会折射底下彩色背景。")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                            .multilineTextAlignment(.center)

                        glassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("玻璃卡片", systemImage: "rectangle.stack.fill")
                                    .font(.headline)
                                Text("glassEffect(.regular) 贴在彩色背景上，边缘有折射和高光，不是单纯模糊。")
                                    .font(.subheadline)
                            }
                            .padding(20)
                        }

                        glassCard {
                            VStack(spacing: 14) {
                                HStack {
                                    Text("着色玻璃")
                                    Spacer()
                                    Toggle("", isOn: $tinted).labelsHidden()
                                }
                                HStack {
                                    Text("开关")
                                    Spacer()
                                    Toggle("", isOn: $isOn).labelsHidden()
                                }
                                Slider(value: $sliderValue)
                                Text("进度 \(Int(sliderValue * 100))%")
                                    .font(.caption.monospacedDigit())
                            }
                            .padding(20)
                        }

                        if #available(iOS 26.0, *) {
                            GlassEffectContainer(spacing: 16) {
                                HStack(spacing: 16) {
                                    Image(systemName: "play.fill")
                                        .frame(width: 56, height: 56)
                                        .glassEffect(.regular.interactive(), in: .circle)
                                    Image(systemName: "pause.fill")
                                        .frame(width: 56, height: 56)
                                        .glassEffect(.regular.interactive(), in: .circle)
                                    Image(systemName: "forward.fill")
                                        .frame(width: 56, height: 56)
                                        .glassEffect(.regular.tint(.orange).interactive(), in: .circle)
                                }
                            }
                            HStack(spacing: 12) {
                                Button("玻璃按钮") {}
                                    .buttonStyle(.glass)
                                Button("突出按钮") {}
                                    .buttonStyle(.glassProminent)
                            }
                            Text("上面是 GlassEffectContainer 里的圆形玻璃按钮，下面是 .glass / .glassProminent 按钮样式。")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                                .multilineTextAlignment(.center)
                        } else {
                            Text("当前系统低于 iOS 26，液态玻璃 API 不可用，已降级显示。")
                                .font(.caption)
                                .foregroundStyle(.white)
                        }

                        ForEach(0..<6, id: \.self) { i in
                            glassCard {
                                HStack {
                                    Image(systemName: ["music.note", "photo.fill", "map.fill",
                                                       "bell.fill", "camera.fill", "bolt.fill"][i])
                                    Text("滚动折射演示 \(i + 1)")
                                    Spacer()
                                }
                                .padding(16)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("液态玻璃专区")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        if #available(iOS 26.0, *) {
            if tinted {
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(.regular.tint(.white.opacity(0.15)),
                                 in: .rect(cornerRadius: 24))
            } else {
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(.clear, in: .rect(cornerRadius: 24))
            }
        } else {
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        }
    }
}
