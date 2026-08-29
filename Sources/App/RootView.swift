import SwiftUI

// 根视图：单一 NavigationStack，沙盒为主屏，其余屏幕通过深链接/工具栏压栈进入。
// 不使用 TabView，与既有 App 的导航结构形成差异（4.3(a) 规避维度之一）。
struct RootView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var settings: SettingsStore
    @EnvironmentObject var sandbox: SandboxModel

    var body: some View {
        NavigationStack(path: $appModel.path) {
            SandboxView(settings: settings, path: $appModel.path)
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
        .preferredColorScheme(.dark)
        .task {
            // 冷启动后处理深链接注入(若有)。F17:不再用 #if DEBUG 守卫,
            // 否则 Release XCUITest 跑时此调用被编译掉。didHandleLaunch 守卫已防重复。
            appModel.handleLaunchArgsIfNeeded()
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .presets:
            PresetsView(path: $appModel.path) { scene in
                sandbox.load(scene)
                appModel.path.removeAll()
            }
        case .gallery:
            GalleryView(path: $appModel.path) { scene in
                sandbox.load(scene)
                appModel.path.removeAll()
            }
        case .settings:
            SettingsView(path: $appModel.path)
        case .about:
            AboutView()
        case .sandbox, .scene:
            // 兜底：深链接对 sandbox/scene 会重置到根，正常不会进入 push 栈
            SandboxView(settings: settings, path: $appModel.path)
        }
    }
}
