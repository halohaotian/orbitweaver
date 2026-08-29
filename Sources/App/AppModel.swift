import Foundation
import SwiftUI

// 应用级协调器：统一管理导航路径、共享沙盒模型与用户设置，并集中处理深链接。
// 标记为 @MainActor，因为 SandboxModel 是 @MainActor（其物理时钟必须跑在主线程，
// 才能与 SwiftUI 渲染同步，避免竞争）。
//
// 深链接有两条入口，互为冗余以保证 E2E 可达：
//  1) 真实 URL Scheme —— `.onOpenURL`，满足“可通过 URL Scheme 导航”的验收项；
//  2) DEBUG 启动参数 `-owroute <route>` —— 在部分 iOS 模拟器版本上 `simctl openurl`
//     会静默跳过自定义 scheme（历史已知问题），因此提供启动参数注入作为可靠回归通道。
@MainActor
final class AppModel: ObservableObject {
    @Published var path: [Route] = []
    @Published var didHandleLaunch: Bool = false

    let settings: SettingsStore
    let sandbox: SandboxModel

    init() {
        self.settings = SettingsStore()
        self.sandbox = SandboxModel()
    }

    // 入口 A：真实 URL Scheme（.onOpenURL）
    func handle(url: URL) {
        if let route = Router.parse(url) {
            apply(route)
        }
    }

    // 入口 B：裸路由字符串（DEBUG 启动参数 / 内部调用 / 测试）
    func handle(routeString: String) {
        if let route = Router.parse(routeString) {
            apply(route)
        }
    }

    #if DEBUG
    // E2E 回归入口：从 CommandLine 读取 `-owroute <route>` 并落地导航。
    // 用 didHandleLaunch 守卫，避免视图多次出现时重复触发。
    func handleLaunchArgsIfNeeded() {
        guard !didHandleLaunch else { return }
        didHandleLaunch = true
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "-owroute"), idx + 1 < args.count {
            handle(routeString: args[idx + 1])
        }
    }
    #else
    // Release 也保留同一钩子,供 XCUITest 注入启动参数(F17:不再用 #if DEBUG 守卫,
    // 否则 Release UITest 跑时此方法被编译掉)。无 launch arg 时是 no-op,生产安全。
    func handleLaunchArgsIfNeeded() {
        guard !didHandleLaunch else { return }
        didHandleLaunch = true
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "-owroute"), idx + 1 < args.count {
            handle(routeString: args[idx + 1])
        }
    }
    #endif

    // 把路由落地为确定的导航栈状态：根（沙盒）+ 至多一层目标屏。
    // 这种“扁平化”策略让深链接后的状态可复现、便于回归断言。
    private func apply(_ route: Route) {
        switch route {
        case .sandbox:
            path = []
        case .scene(let key):
            loadScene(key: key)
            path = []
        default:
            // presets / gallery / settings / about：根沙盒之上压入目标屏
            path = [route]
        }
    }

    // scene/{key}：优先匹配内置预设（稳定、离线），其次匹配画廊已保存场景。
    private func loadScene(key: String) {
        if let preset = PresetCatalog.find(key: key) {
            sandbox.load(preset)
            return
        }
        if let dir = try? SceneStore.defaultDirectory(),
           let store = try? SceneStore(directory: dir),
           let saved = store.load(key: key) {
            sandbox.load(saved)
        }
    }
}
