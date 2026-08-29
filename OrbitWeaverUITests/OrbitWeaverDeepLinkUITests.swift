import XCTest

// 真机 UI 断言验证:每个测试注入启动参数 deep link,断言目标屏幕的 navigationBar 渲染。
// OrbitWeaver 启动参数格式: -owroute <route> (双参数,带空格)
// 路由表(Router.swift):
//   -owroute sandbox   → root Sandbox     → navigationTitle "OrbitWeaver"
//   -owroute presets   → push Presets     → navigationTitle "Presets"
//   -owroute gallery   → push Gallery     → navigationTitle "Gallery"
//   -owroute settings  → push Settings    → navigationTitle "Settings"
//   -owroute about     → push About       → navigationTitle "About"
// 注意:OrbitWeaver 不用 TabView,而是单一 NavigationStack + push。
final class OrbitWeaverDeepLinkUITests: XCTestCase {

    private func launchWithRoute(_ route: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-owroute", route]
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 10)
        return app
    }

    func testSandboxRendersOnColdLaunch() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.navigationBars["OrbitWeaver"].waitForExistence(timeout: 10),
                      "Sandbox (root) should render on cold launch")
    }

    func testDeepLinkToPresets() {
        let app = launchWithRoute("presets")
        XCTAssertTrue(app.navigationBars["Presets"].waitForExistence(timeout: 10),
                      "Presets should appear via -owroute presets")
    }

    func testDeepLinkToGallery() {
        let app = launchWithRoute("gallery")
        XCTAssertTrue(app.navigationBars["Gallery"].waitForExistence(timeout: 10),
                      "Gallery should appear via -owroute gallery")
    }

    func testDeepLinkToSettings() {
        let app = launchWithRoute("settings")
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 10),
                      "Settings should appear via -owroute settings")
    }

    func testDeepLinkToAbout() {
        let app = launchWithRoute("about")
        XCTAssertTrue(app.navigationBars["About"].waitForExistence(timeout: 10),
                      "About should appear via -owroute about")
    }
}
