# 测试iOS API

纯原生 Swift / SwiftUI iOS 应用，用 GitHub Actions（`xcode-27` runner，Xcode 27）构建，无签名 `.ipa`，需自签安装。

## 三个专区

### ① iOS API 专区
分区展示各类 iOS API，每个都能真调用看结果：
- 设备与系统：设备信息/电量、屏幕亮度、触感反馈、剪贴板
- 传感器与定位：加速度/陀螺仪（CoreMotion）、定位（CoreLocation）
- 权限与硬件：本地通知、相机权限/闪光灯、相册选取（PhotosUI）、Face ID/Touch ID
- 文件与网络：Documents 读写、文件选取、URLSession 请求、网络状态监测（Network）

### ② 液态玻璃专区
原生 Liquid Glass 演示：`glassEffect`、`GlassEffectContainer`、`.glass` / `.glassProminent` 按钮样式（iOS 26+ 真 API），低版本自动降级为毛玻璃材质。彩色背景上滚动看折射。

### ③ 灵动岛专区
Live Activity（ActivityKit + Widget Extension）：
- 演示模板：计时器、下载进度、音乐、外卖、运动，一键启动
- 自定义模板：填标题/副标题/选图标/拖进度，启动后可更新、结束
- 灵动岛只在 iPhone 14 Pro 及以后显示，其它机型在锁屏显示实时活动

## 构建

GitHub Actions workflow `.github/workflows/build.yml`：`xcode-27` runner + XcodeGen 生成工程 + `xcodebuild` 无签名编译，打包 unsigned IPA 上传 artifact。推送到 main 或手动触发。

本地构建（Mac）：

```bash
brew install xcodegen
xcodegen generate
open TestIOSAPI.xcodeproj
```

部署目标 iOS 17.0，液态玻璃效果需 iOS 26+。

## 自签安装

产物是**无签名 IPA**，不能直接装。用 AltStore、SideStore、Sideloadly 等工具用自己的 Apple ID 自签后安装（免费账号签名 7 天过期，需续签）。灵动岛/实时活动在自签下可用，但需在系统设置里允许本 App 的实时活动。

## 许可

MIT © 2026 鈴木
