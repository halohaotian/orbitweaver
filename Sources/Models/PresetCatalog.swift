import Foundation

// 精选预设场景目录：每个预设是一组精心调参的天体，开箱即用。
// key 同时作为深链接 scene/{key} 的稳定标识（ASCII slug）。
enum PresetCatalog {
    // 默认世界尺寸（逻辑点），预设以此坐标系布置天体；运行时按屏幕居中缩放
    static let worldWidth: Double = 400
    static let worldHeight: Double = 800

    static let all: [Scene] = [
        Scene(
            key: "binary-star",
            name: "Binary Star",
            subtitle: "Two stars locked in an eternal waltz",
            bodies: [
                Body(x: 170, y: 400, vx: 0, vy: -55, mass: 900, radius: 13, colorIndex: 0),
                Body(x: 230, y: 400, vx: 0, vy: 55, mass: 900, radius: 13, colorIndex: 3)
            ]
        ),
        Scene(
            key: "solar-dance",
            name: "Solar Dance",
            subtitle: "A golden sun orbited by a court of planets",
            bodies: [
                Body(x: 200, y: 400, mass: 6000, radius: 20, colorIndex: 0, isFixed: false),
                Body(x: 200, y: 300, vx: 150, mass: 30, radius: 6, colorIndex: 1),
                Body(x: 200, y: 230, vx: 175, mass: 22, radius: 5, colorIndex: 4),
                Body(x: 200, y: 160, vx: 205, mass: 18, radius: 4, colorIndex: 2)
            ]
        ),
        Scene(
            key: "three-body",
            name: "Three-Body",
            subtitle: "The chaotic dance of three equal suns",
            bodies: [
                Body(x: 200, y: 300, vx: 60, mass: 700, radius: 12, colorIndex: 0),
                Body(x: 130, y: 460, vx: -30, vy: -52, mass: 700, radius: 12, colorIndex: 2),
                Body(x: 270, y: 460, vx: -30, vy: 52, mass: 700, radius: 12, colorIndex: 4)
            ]
        ),
        Scene(
            key: "ring-system",
            name: "Ring System",
            subtitle: "A planet circled by a halo of moonlets",
            bodies: ringBodies()
        ),
        Scene(
            key: "swarm-cluster",
            name: "Swarm Cluster",
            subtitle: "A glittering cloud of wandering stars",
            bodies: swarmBodies()
        ),
        Scene(
            key: "black-hole",
            name: "Black Hole",
            subtitle: "A massive anchor devouring everything nearby",
            bodies: blackHoleBodies()
        ),
        Scene(
            key: "figure-eight",
            name: "Figure-Eight",
            subtitle: "Three bodies tracing a single looping path",
            bodies: figureEightBodies()
        )
    ]

    static func find(key: String) -> Scene? {
        all.first { $0.key == key }
    }

    // ---- 构造器：把规则几何转换成 Body 数组 ----
    private static func ringBodies() -> [Body] {
        var bodies: [Body] = [
            Body(x: 200, y: 400, mass: 5000, radius: 16, colorIndex: 5)
        ]
        let count = 14
        for i in 0..<count {
            let angle = Double(i) / Double(count) * 2 * .pi
            let r = 140.0
            let x = 200 + r * cos(angle)
            let y = 400 + r * sin(angle)
            // 切向速度产生近似圆轨道：v = sqrt(G*M/r)
            let speed = sqrt(5200.0 * 5000.0 / r) * 0.98
            let vx = -speed * sin(angle)
            let vy = speed * cos(angle)
            bodies.append(Body(x: x, y: y, vx: vx, vy: vy, mass: 12, radius: 4, colorIndex: i % 6))
        }
        return bodies
    }

    private static func swarmBodies() -> [Body] {
        var bodies: [Body] = [
            Body(x: 200, y: 400, mass: 3000, radius: 14, colorIndex: 0)
        ]
        // 用确定性伪随机（基于索引）保证每次加载一致、可复现
        for i in 0..<26 {
            let seed = Double(i)
            let angle = seed * 2.39996323 // 黄金角，分布均匀
            let r = 60 + (seed * 13).truncatingRemainder(dividingBy: 150)
            let x = 200 + r * cos(angle)
            let y = 400 + r * sin(angle)
            let speed = sqrt(5200.0 * 3000.0 / r) * (0.85 + (seed * 0.07).truncatingRemainder(dividingBy: 0.3))
            let vx = -speed * sin(angle)
            let vy = speed * cos(angle)
            bodies.append(Body(x: x, y: y, vx: vx, vy: vy, mass: 8, radius: 3, colorIndex: i % 7))
        }
        return bodies
    }

    private static func blackHoleBodies() -> [Body] {
        var bodies: [Body] = [
            Body(x: 200, y: 400, mass: 12000, radius: 10, colorIndex: 6, isFixed: true)
        ]
        for i in 0..<10 {
            let angle = Double(i) / 10.0 * 2 * .pi
            let r = 80.0 + Double(i) * 14
            let x = 200 + r * cos(angle)
            let y = 400 + r * sin(angle)
            let speed = sqrt(5200.0 * 12000.0 / r) * 0.9
            bodies.append(Body(x: x, y: y, vx: -speed * sin(angle), vy: speed * cos(angle),
                               mass: 15, radius: 4, colorIndex: (i + 1) % 7))
        }
        return bodies
    }

    // 经典三体八字解（缩放到屏幕坐标系），三体共享一条 8 字轨道
    private static func figureEightBodies() -> [Body] {
        let scale = 130.0
        let cx = 200.0
        let cy = 400.0
        // Chenciner-Montgomery 八字解的归一化初值
        let vScale = sqrt(5200.0) * 0.62
        return [
            Body(x: cx + 0.97000436 * scale, y: cy - 0.24308753 * scale,
                 vx: -0.466203685 * vScale, vy: -0.43236573 * vScale, mass: 400, radius: 10, colorIndex: 1),
            Body(x: cx - 0.97000436 * scale, y: cy + 0.24308753 * scale,
                 vx: -0.466203685 * vScale, vy: -0.43236573 * vScale, mass: 400, radius: 10, colorIndex: 2),
            Body(x: cx, y: cy,
                 vx: 0.93240737 * vScale, vy: 0.86473146 * vScale, mass: 400, radius: 10, colorIndex: 4)
        ]
    }
}
