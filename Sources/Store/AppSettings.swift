import SwiftUI

// 用户偏好设置：用 @AppStorage 持久化到 UserDefaults。
// 所有项都有明确默认值，保证首次启动即可正常运行。
struct AppSettings: Hashable {
    var showTrails: Bool
    var showGrid: Bool
    var glow: Bool
    var timeScale: Double
    var gravityScale: Double

    static let `default` = AppSettings(
        showTrails: true,
        showGrid: false,
        glow: true,
        timeScale: 1.0,
        gravityScale: 1.0
    )
}

// ObservableObject 包装，供 SwiftUI 视图订阅；
// 单元测试直接用值类型 AppSettings 即可，无需此类的运行时环境。
final class SettingsStore: ObservableObject {
    @AppStorage("ow.showTrails") var showTrails: Bool = true
    @AppStorage("ow.showGrid") var showGrid: Bool = false
    @AppStorage("ow.glow") var glow: Bool = true
    @AppStorage("ow.timeScale") var timeScale: Double = 1.0
    @AppStorage("ow.gravityScale") var gravityScale: Double = 1.0

    func reset() {
        showTrails = AppSettings.default.showTrails
        showGrid = AppSettings.default.showGrid
        glow = AppSettings.default.glow
        timeScale = AppSettings.default.timeScale
        gravityScale = AppSettings.default.gravityScale
    }

    var snapshot: AppSettings {
        AppSettings(showTrails: showTrails, showGrid: showGrid, glow: glow,
                    timeScale: timeScale, gravityScale: gravityScale)
    }
}
