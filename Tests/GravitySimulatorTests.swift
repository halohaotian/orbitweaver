import XCTest
@testable import OrbitWeaver

// 物理引擎单测：验证半隐式欧拉积分、限速、碰撞合并与固定天体不动等核心不变量。
final class GravitySimulatorTests: XCTestCase {

    func testEmptyInputReturnsEmpty() {
        let out = GravitySimulator.integrate([], dt: 1.0 / 60.0, config: .default)
        XCTAssertTrue(out.isEmpty)
    }

    func testFixedBodyDoesNotMove() {
        let fixed = Body(x: 100, y: 100, mass: 1000, radius: 10, isFixed: true)
        let out = GravitySimulator.integrate([fixed], dt: 1.0 / 60.0, config: .default)
        XCTAssertEqual(out[0].x, 100, accuracy: 1e-9)
        XCTAssertEqual(out[0].y, 100, accuracy: 1e-9)
    }

    func testTwoBodiesAttractAndCloseIn() {
        let cfg = GravitySimulator.Config(gravityConstant: 5200, softening: 7,
                                          maxSpeed: 1400, enableMerging: false)
        let a = Body(x: 100, y: 400, mass: 500, radius: 8, colorIndex: 0)
        let b = Body(x: 300, y: 400, mass: 500, radius: 8, colorIndex: 1)
        var bodies = [a, b]
        let d0 = abs(bodies[1].x - bodies[0].x)
        for _ in 0..<30 {
            bodies = GravitySimulator.integrate(bodies, dt: 1.0 / 60.0, config: cfg)
        }
        let d1 = abs(bodies[1].x - bodies[0].x)
        XCTAssertLessThan(d1, d0, "两个相互吸引的天体应当彼此靠近")
    }

    func testMaxSpeedIsClamped() {
        let cfg = GravitySimulator.Config(gravityConstant: 5200, softening: 1,
                                          maxSpeed: 50, enableMerging: false)
        let anchor = Body(x: 100, y: 400, mass: 100_000, radius: 5, colorIndex: 0, isFixed: true)
        let probe = Body(x: 101, y: 400, mass: 1, radius: 3, colorIndex: 1)
        var bodies = [anchor, probe]
        for _ in 0..<30 {
            bodies = GravitySimulator.integrate(bodies, dt: 1.0 / 60.0, config: cfg)
        }
        let sp = (bodies[1].vx * bodies[1].vx + bodies[1].vy * bodies[1].vy).squareRoot()
        XCTAssertLessThanOrEqual(sp, 50.0 + 1e-6, "速度不得超过配置上限")
    }

    func testMergingReducesCountAndConservesMass() {
        let cfg = GravitySimulator.Config(gravityConstant: 5200, softening: 1,
                                          maxSpeed: 1400, enableMerging: true)
        // 两体初始即重叠（中心距 10 < 半径和 40），首步即合并
        let a = Body(x: 195, y: 400, vx: 50, mass: 120, radius: 20, colorIndex: 0)
        let b = Body(x: 205, y: 400, vx: -50, mass: 80, radius: 20, colorIndex: 1)
        let out = GravitySimulator.integrate([a, b], dt: 1.0 / 60.0, config: cfg)
        XCTAssertEqual(out.count, 1, "重叠天体应合并为一个")
        XCTAssertEqual(out[0].mass, 200, accuracy: 1e-6, "合并后质量守恒")
    }

    func testNoMergingKeepsCount() {
        let cfg = GravitySimulator.Config(gravityConstant: 5200, softening: 1,
                                          maxSpeed: 1400, enableMerging: false)
        let a = Body(x: 195, y: 400, mass: 100, radius: 20, colorIndex: 0)
        let b = Body(x: 205, y: 400, mass: 100, radius: 20, colorIndex: 1)
        let out = GravitySimulator.integrate([a, b], dt: 1.0 / 60.0, config: cfg)
        XCTAssertEqual(out.count, 2, "关闭合并时数量不变")
    }
}
