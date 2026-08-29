import Foundation

// 单个天体：位置/速度/质量/半径/配色索引。
// 使用 Double 保证物理积分精度，同时 Codable 便于场景持久化为 JSON。
struct Body: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var mass: Double
    var radius: Double
    var colorIndex: Int
    // 固定天体（如黑洞/中心恒星）不参与位移，仅作为引力源，提升长期运行稳定性
    var isFixed: Bool

    init(
        id: UUID = UUID(),
        x: Double,
        y: Double,
        vx: Double = 0,
        vy: Double = 0,
        mass: Double,
        radius: Double,
        colorIndex: Int = 0,
        isFixed: Bool = false
    ) {
        self.id = id
        self.x = x
        self.y = y
        self.vx = vx
        self.vy = vy
        self.mass = mass
        self.radius = radius
        self.colorIndex = colorIndex
        self.isFixed = isFixed
    }

    // 与另一个天体的距离平方（含软化项，避免两体无限接近时的奇点）
    func distanceSquared(to other: Body, softening: Double) -> Double {
        let dx = other.x - x
        let dy = other.y - y
        return dx * dx + dy * dy + softening * softening
    }
}
