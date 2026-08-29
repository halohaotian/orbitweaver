import Foundation

// N 体引力模拟器：基于平方反比定律（万有引力）。
// 设计为纯函数式，便于单元测试（输入确定 -> 输出确定，无隐藏状态）。
//
// 积分方法：半隐式欧拉（symplectic Euler）—— 先用当前速度更新位置、
// 再用新位置计算加速度更新速度，相比朴素欧拉能显著减少轨道能量漂移，
// 使天体能长时间稳定绕行而不飞散。
struct GravitySimulator {
    struct Config: Equatable {
        var gravityConstant: Double   // G，针对屏幕坐标系调参
        var softening: Double         // 软化长度，避免 r->0 时力无穷大
        var maxSpeed: Double          // 速度上限，防止极端弹弓把天体甩出屏幕
        var enableMerging: Bool       // 是否在碰撞时合并（动量守恒），提升长期稳定性

        static let `default` = Config(
            gravityConstant: 5200,
            softening: 7,
            maxSpeed: 1400,
            enableMerging: true
        )
    }

    // 单步积分（纯函数）：返回更新后的天体数组，不修改入参。
    // dt 为时间步长（秒），gravityScale 用于运行时滑块缩放 G。
    static func integrate(
        _ bodies: [Body],
        dt: Double,
        config: Config,
        gravityScale: Double = 1.0
    ) -> [Body] {
        guard !bodies.isEmpty else { return bodies }
        let n = bodies.count
        var ax = [Double](repeating: 0, count: n)
        var ay = [Double](repeating: 0, count: n)
        let g = config.gravityConstant * gravityScale
        let soft = config.softening

        // 成对计算引力（i<j，对称贡献），O(n^2) 对少量天体足够
        for i in 0..<n {
            for j in (i + 1)..<n {
                let dx = bodies[j].x - bodies[i].x
                let dy = bodies[j].y - bodies[i].y
                let distSq = dx * dx + dy * dy + soft * soft
                let dist = sqrt(distSq)
                // 单位质量受到的力大小 = G * m_other / distSq
                let invDist = 1.0 / dist
                let fOverDist = g / (distSq * dist)
                let fx = fOverDist * dx
                let fy = fOverDist * dy
                // a_i += G * m_j * (dx,dy) / dist^3
                ax[i] += fx * bodies[j].mass
                ay[i] += fy * bodies[j].mass
                // a_j -= G * m_i * (dx,dy) / dist^3 （牛顿第三定律）
                ax[j] -= fx * bodies[i].mass
                ay[j] -= fy * bodies[i].mass
            }
        }

        var result = bodies
        for i in 0..<n {
            guard !result[i].isFixed else { continue }
            // 半隐式欧拉：先更新速度，再用新速度更新位置
            result[i].vx += ax[i] * dt
            result[i].vy += ay[i] * dt
            clampSpeed(&result[i], max: config.maxSpeed)
            result[i].x += result[i].vx * dt
            result[i].y += result[i].vy * dt
        }

        if config.enableMerging {
            result = mergeCollisions(result)
        }
        return result
    }

    // 限速：防止数值爆炸导致天体瞬移出屏幕
    private static func clampSpeed(_ body: inout Body, max: Double) {
        let sp = sqrt(body.vx * body.vx + body.vy * body.vy)
        if sp > max {
            let k = max / sp
            body.vx *= k
            body.vy *= k
        }
    }

    // 碰撞合并：两体中心距离小于半径之和时，按动量守恒合并为一个大天体，
    // 半径按面积叠加近似（r=sqrt(r1^2+r2^2)），颜色取质量较大者。
    private static func mergeCollisions(_ bodies: [Body]) -> [Body] {
        var working = bodies
        var merged = true
        while merged {
            merged = false
            outer: for i in 0..<working.count {
                for j in (i + 1)..<working.count {
                    let dx = working[j].x - working[i].x
                    let dy = working[j].y - working[i].y
                    let touch = working[i].radius + working[j].radius
                    if dx * dx + dy * dy < touch * touch {
                        let a = working[i]
                        let b = working[j]
                        let totalMass = a.mass + b.mass
                        // 动量守恒：v = (m1*v1 + m2*v2)/(m1+m2)
                        let cx = (a.x * a.mass + b.x * b.mass) / totalMass
                        let cy = (a.y * a.mass + b.y * b.mass) / totalMass
                        let cvx = (a.vx * a.mass + b.vx * b.mass) / totalMass
                        let cvy = (a.vy * a.mass + b.vy * b.mass) / totalMass
                        let radius = sqrt(a.radius * a.radius + b.radius * b.radius)
                        let dominant = a.mass >= b.mass ? a : b
                        let combined = Body(
                            id: dominant.id,
                            x: cx, y: cy,
                            vx: cvx, vy: cvy,
                            mass: totalMass,
                            radius: radius,
                            colorIndex: dominant.colorIndex,
                            isFixed: a.isFixed || b.isFixed
                        )
                        working[i] = combined
                        working.remove(at: j)
                        merged = true
                        break outer
                    }
                }
            }
        }
        return working
    }
}
