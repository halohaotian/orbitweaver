import XCTest
@testable import OrbitWeaver

// 路由解析单测：覆盖完整 URL、裸路径、scene 带参、非法输入与大小写。
// 这是深链接导航的核心，必须稳定可复现。
final class RouterTests: XCTestCase {

    func testFullURLRoutes() {
        XCTAssertEqual(Router.parse("orbitweaver://sandbox"), .sandbox)
        XCTAssertEqual(Router.parse("orbitweaver://presets"), .presets)
        XCTAssertEqual(Router.parse("orbitweaver://gallery"), .gallery)
        XCTAssertEqual(Router.parse("orbitweaver://settings"), .settings)
        XCTAssertEqual(Router.parse("orbitweaver://about"), .about)
    }

    func testBarePathRoutes() {
        // DEBUG 启动参数注入用的是裸路径形式
        XCTAssertEqual(Router.parse("sandbox"), .sandbox)
        XCTAssertEqual(Router.parse("presets"), .presets)
        XCTAssertEqual(Router.parse("gallery"), .gallery)
        XCTAssertEqual(Router.parse("settings"), .settings)
        XCTAssertEqual(Router.parse("about"), .about)
    }

    func testSceneRouteWithKey() {
        XCTAssertEqual(Router.parse("orbitweaver://scene/solar-dance"), .scene("solar-dance"))
        XCTAssertEqual(Router.parse("scene/black-hole"), .scene("black-hole"))
    }

    func testSceneRouteStripsQueryAndFragment() {
        XCTAssertEqual(Router.parse("orbitweaver://scene/binary-star?foo=bar"), .scene("binary-star"))
        XCTAssertEqual(Router.parse("orbitweaver://scene/binary-star#frag"), .scene("binary-star"))
    }

    func testSceneRouteWithoutKeyIsInvalid() {
        XCTAssertNil(Router.parse("orbitweaver://scene"))
        XCTAssertNil(Router.parse("orbitweaver://scene/"))
    }

    func testCaseInsensitiveHost() {
        XCTAssertEqual(Router.parse("orbitweaver://PRESETS"), .presets)
        XCTAssertEqual(Router.parse("orbitweaver://Settings"), .settings)
    }

    func testInvalidAndEmpty() {
        XCTAssertNil(Router.parse(""))
        XCTAssertNil(Router.parse("   "))
        XCTAssertNil(Router.parse("orbitweaver://unknown"))
        XCTAssertNil(Router.parse("nonsense"))
    }

    func testURLRoundtrip() {
        for route in [Route.sandbox, .presets, .gallery, .settings, .about] {
            let url = Router.url(for: route)
            XCTAssertEqual(Router.parse(url), route)
        }
        let sceneRoute = Route.scene("figure-eight")
        XCTAssertEqual(Router.parse(Router.url(for: sceneRoute)), sceneRoute)
    }

    func testURLFromURLType() {
        let url = URL(string: "orbitweaver://gallery")!
        XCTAssertEqual(Router.parse(url), .gallery)
    }

    func testSchemeConstant() {
        XCTAssertEqual(Router.scheme, "orbitweaver")
    }
}
