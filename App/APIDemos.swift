import AVFoundation
import CoreLocation
import CoreMotion
import LocalAuthentication
import Network
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications

struct APIDemoListView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("设备与系统") {
                    link("设备信息", "iphone", DeviceDemoView())
                    link("屏幕与亮度", "sun.max.fill", ScreenDemoView())
                    link("触感反馈", "hand.tap.fill", HapticsDemoView())
                    link("剪贴板", "doc.on.clipboard.fill", ClipboardDemoView())
                }
                Section("传感器与定位") {
                    link("传感器（加速度/陀螺仪）", "gyroscope", MotionDemoView())
                    link("定位", "location.fill", LocationDemoView())
                }
                Section("权限与硬件") {
                    link("通知", "bell.fill", NotificationDemoView())
                    link("相机与闪光灯", "camera.fill", CameraDemoView())
                    link("相册选取", "photo.fill", PhotoDemoView())
                    link("生物识别", "faceid", BiometricDemoView())
                }
                Section("文件与网络") {
                    link("文件读写", "folder.fill", FileDemoView())
                    link("网络请求与状态", "network", NetworkDemoView())
                }
            }
            .navigationTitle("iOS API 专区")
        }
    }

    private func link<V: View>(_ title: String, _ icon: String, _ view: V) -> some View {
        NavigationLink {
            view.navigationTitle(title)
        } label: {
            Label(title, systemImage: icon)
        }
    }
}

struct DeviceDemoView: View {
    @State private var battery = "点按钮读取"
    var body: some View {
        Form {
            LabeledContent("设备", value: UIDevice.current.model)
            LabeledContent("系统", value: "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
            LabeledContent("设备名", value: UIDevice.current.name)
            LabeledContent("电量", value: battery)
            Button("读取电量") {
                UIDevice.current.isBatteryMonitoringEnabled = true
                let level = UIDevice.current.batteryLevel
                battery = level < 0 ? "模拟器读不到" : "\(Int(level * 100))%"
            }
        }
    }
}

struct ScreenDemoView: View {
    @State private var brightness = Double(UIScreen.main.brightness)
    var body: some View {
        Form {
            LabeledContent("分辨率", value: "\(Int(UIScreen.main.bounds.width))×\(Int(UIScreen.main.bounds.height)) @\(Int(UIScreen.main.scale))x")
            VStack(alignment: .leading) {
                Text("亮度 \(Int(brightness * 100))%")
                Slider(value: $brightness) { _ in
                    UIScreen.main.brightness = CGFloat(brightness)
                }
            }
        }
    }
}

struct HapticsDemoView: View {
    var body: some View {
        Form {
            Button("轻震动") { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
            Button("中震动") { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
            Button("重震动") { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
            Button("成功通知震动") { UINotificationFeedbackGenerator().notificationOccurred(.success) }
            Button("错误通知震动") { UINotificationFeedbackGenerator().notificationOccurred(.error) }
            Button("选择震动") { UISelectionFeedbackGenerator().selectionChanged() }
        }
    }
}

struct ClipboardDemoView: View {
    @State private var text = "PlankHot 测试iOS API"
    @State private var read = ""
    var body: some View {
        Form {
            TextField("要复制的文字", text: $text)
            Button("复制到剪贴板") { UIPasteboard.general.string = text }
            Button("读取剪贴板") { read = UIPasteboard.general.string ?? "（空）" }
            if !read.isEmpty { Text("读到：\(read)") }
        }
    }
}

final class MotionManager: ObservableObject {
    @Published var accel = "未启动"
    @Published var gyro = "未启动"
    private let manager = CMMotionManager()

    func start() {
        manager.accelerometerUpdateInterval = 0.2
        manager.gyroUpdateInterval = 0.2
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let a = data?.acceleration else { return }
            self?.accel = String(format: "x %.2f  y %.2f  z %.2f", a.x, a.y, a.z)
        }
        manager.startGyroUpdates(to: .main) { [weak self] data, _ in
            guard let r = data?.rotationRate else { return }
            self?.gyro = String(format: "x %.2f  y %.2f  z %.2f", r.x, r.y, r.z)
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
        manager.stopGyroUpdates()
        accel = "已停止"
        gyro = "已停止"
    }
}

struct MotionDemoView: View {
    @StateObject private var motion = MotionManager()
    var body: some View {
        Form {
            LabeledContent("加速度", value: motion.accel)
            LabeledContent("陀螺仪", value: motion.gyro)
            Button("启动传感器") { motion.start() }
            Button("停止", role: .destructive) { motion.stop() }
        }
        .onDisappear { motion.stop() }
    }
}

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var result = "未请求"
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func request() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
        result = "请求中…"
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        result = String(format: "纬度 %.6f\n经度 %.6f\n精度 ±%.0f 米",
                        loc.coordinate.latitude, loc.coordinate.longitude, loc.horizontalAccuracy)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        result = "失败：\(error.localizedDescription)"
    }
}

struct LocationDemoView: View {
    @StateObject private var location = LocationManager()
    var body: some View {
        Form {
            Text(location.result)
            Button("请求定位") { location.request() }
        }
    }
}

struct NotificationDemoView: View {
    @State private var status = "未请求"
    var body: some View {
        Form {
            Text(status)
            Button("请求通知权限") {
                UNUserNotificationCenter.current()
                    .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                        DispatchQueue.main.async {
                            status = granted ? "已授权" : "被拒绝"
                        }
                    }
            }
            Button("3 秒后发一条通知") {
                let content = UNMutableNotificationContent()
                content.title = "测试iOS API"
                content.body = "这是本地通知演示，切到后台等 3 秒"
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
                let request = UNNotificationRequest(identifier: UUID().uuidString,
                                                    content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request) { error in
                    DispatchQueue.main.async {
                        status = error == nil ? "已安排，3 秒后送达" : "失败：\(error!.localizedDescription)"
                    }
                }
            }
        }
    }
}

struct CameraDemoView: View {
    @State private var status = "未检查"
    @State private var torchOn = false
    var body: some View {
        Form {
            Text(status)
            Button("检查相机权限") {
                let auth = AVCaptureDevice.authorizationStatus(for: .video)
                status = "权限状态：\(auth.rawValue)（0未定 1受限 2拒绝 3已授权）"
                if auth == .notDetermined {
                    AVCaptureDevice.requestAccess(for: .video) { granted in
                        DispatchQueue.main.async {
                            status = granted ? "相机已授权" : "相机被拒绝"
                        }
                    }
                }
            }
            Button(torchOn ? "关闪光灯" : "开闪光灯") {
                guard let device = AVCaptureDevice.default(for: .video),
                      device.hasTorch else {
                    status = "这台设备没有闪光灯"
                    return
                }
                do {
                    try device.lockForConfiguration()
                    torchOn.toggle()
                    device.torchMode = torchOn ? .on : .off
                    device.unlockForConfiguration()
                    status = torchOn ? "闪光灯开" : "闪光灯关"
                } catch {
                    status = "失败：\(error.localizedDescription)"
                }
            }
        }
    }
}

struct PhotoDemoView: View {
    @State private var item: PhotosPickerItem?
    @State private var image: Image?
    @State private var info = "还没选"
    var body: some View {
        Form {
            PhotosPicker(selection: $item, matching: .images) {
                Label("从相册选一张", systemImage: "photo.on.rectangle")
            }
            Text(info)
            if let image {
                image.resizable().scaledToFit().frame(maxHeight: 300)
            }
        }
        .onChange(of: item) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    image = Image(uiImage: uiImage)
                    info = "已选：\(Int(uiImage.size.width))×\(Int(uiImage.size.height))，\(data.count / 1024) KB"
                } else {
                    info = "读取失败"
                }
            }
        }
    }
}

struct BiometricDemoView: View {
    @State private var status = "未验证"
    var body: some View {
        Form {
            Text(status)
            Button("验证 Face ID / Touch ID") {
                let context = LAContext()
                var error: NSError?
                if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
                    context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                           localizedReason: "演示生物识别 API") { success, _ in
                        DispatchQueue.main.async {
                            status = success ? "验证成功" : "验证失败或取消"
                        }
                    }
                } else {
                    status = "不可用：\(error?.localizedDescription ?? "无生物识别硬件")"
                }
            }
        }
    }
}

struct FileDemoView: View {
    @State private var result = "未操作"
    @State private var showImporter = false

    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("api-test.txt")
    }

    var body: some View {
        Form {
            Text(result)
            Button("写入测试文件") {
                do {
                    try "PlankHot 测试iOS API \(Date())"
                        .write(to: fileURL, atomically: true, encoding: .utf8)
                    result = "已写入 \(fileURL.lastPathComponent)"
                } catch {
                    result = "写入失败：\(error.localizedDescription)"
                }
            }
            Button("读回测试文件") {
                result = (try? String(contentsOf: fileURL, encoding: .utf8)) ?? "读不到，先写入"
            }
            Button("从文件 App 选取文件") { showImporter = true }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.item]) { outcome in
            switch outcome {
            case .success(let url):
                result = "选了：\(url.lastPathComponent)"
            case .failure(let error):
                result = "失败：\(error.localizedDescription)"
            }
        }
    }
}

final class NetworkMonitor: ObservableObject {
    @Published var path = "未监测"
    private let monitor = NWPathMonitor()

    func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                let kind = path.usesInterfaceType(.wifi) ? "Wi-Fi"
                    : path.usesInterfaceType(.cellular) ? "蜂窝" : "其它"
                self?.path = path.status == .satisfied ? "已连接（\(kind)）" : "未连接"
            }
        }
        monitor.start(queue: .main)
    }
}

struct NetworkDemoView: View {
    @StateObject private var monitor = NetworkMonitor()
    @State private var fetchResult = "未请求"
    var body: some View {
        Form {
            LabeledContent("网络状态", value: monitor.path)
            Text(fetchResult)
            Button("请求 example.com") {
                fetchResult = "请求中…"
                Task {
                    do {
                        let (data, response) = try await URLSession.shared
                            .data(from: URL(string: "https://example.com")!)
                        let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                        fetchResult = "HTTP \(code)，收到 \(data.count) 字节"
                    } catch {
                        fetchResult = "失败：\(error.localizedDescription)"
                    }
                }
            }
        }
        .onAppear { monitor.start() }
    }
}
