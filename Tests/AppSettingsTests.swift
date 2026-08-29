import XCTest
@testable import OrbitWeaver

// 设置单测：默认值正确，reset() 能恢复默认。
final class AppSettingsTests: XCTestCase {

    func testDefaultValues() {
        let d = AppSettings.default
        XCTAssertTrue(d.showTrails)
        XCTAssertFalse(d.showGrid)
        XCTAssertTrue(d.glow)
        XCTAssertEqual(d.timeScale, 1.0, accuracy: 1e-9)
        XCTAssertEqual(d.gravityScale, 1.0, accuracy: 1e-9)
    }

    @MainActor
    func testSettingsStoreResetRestoresDefaults() {
        let store = SettingsStore()
        // 先改成非默认值
        store.showTrails = false
        store.showGrid = true
        store.glow = false
        store.timeScale = 2.5
        store.gravityScale = 0.3
        // 再 reset
        store.reset()
        // 应恢复默认
        let snap = store.snapshot
        XCTAssertEqual(snap, AppSettings.default)
    }

    func testSettingsEquality() {
        let a = AppSettings(showTrails: true, showGrid: false, glow: true, timeScale: 1.0, gravityScale: 1.0)
        let b = AppSettings(showTrails: true, showGrid: false, glow: true, timeScale: 1.0, gravityScale: 1.0)
        XCTAssertEqual(a, b)
        let c = AppSettings(showTrails: false, showGrid: false, glow: true, timeScale: 1.0, gravityScale: 1.0)
        XCTAssertNotEqual(a, c)
    }
}
