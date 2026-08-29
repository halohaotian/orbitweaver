import SwiftUI

// 注意：本模块定义了模型类型 `Scene`（引力场景），会遮蔽 SwiftUI 的 `Scene` 协议，
// 因此 App 协议要求的 body 返回类型必须显式写作 `some SwiftUI.Scene` 以消歧义。
@main
struct OrbitWeaverApp: App {
    // 唯一的应用状态源：路由 + 共享沙盒 + 设置，全部通过环境注入到子视图，
    // 避免多实例 SandboxModel 导致的物理状态不一致。
    @StateObject private var appModel = AppModel()

    var body: some SwiftUI.Scene {
        WindowGroup {
            RootView()
                .environmentObject(appModel)
                .environmentObject(appModel.settings)
                .environmentObject(appModel.sandbox)
                .onAppear {
                    // E2E 钩子:从启动参数 -owroute <route> 注入深链接。
                    // simctl openurl 对自定义 scheme 不稳,XCUITest 用启动参数注入。
                    appModel.handleLaunchArgsIfNeeded()
                }
                .onOpenURL { url in
                    appModel.handle(url: url)
                }
        }
    }
}
