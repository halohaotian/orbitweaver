import Foundation
import SwiftUI

// 实时模拟模型：持有天体与拖尾，按固定时间步驱动 GravitySimulator。
// @MainActor 保证 UI 线程安全；Timer 提供 ~60fps 的心跳。
@MainActor
final class SandboxModel: ObservableObject {
    @Published private(set) var bodies: [Body] = []
    @Published private(set) var trails: [[CGPoint]] = []
    @Published var isRunning: Bool = true
    @Published var timeScale: Double = 1.0
    @Published var gravityScale: Double = 1.0
    @Published var showTrails: Bool = true
    @Published var glow: Bool = true

    // 物理子步细分：每帧切多步小 dt，提升高速场景的数值稳定性
    private let substeps = 2
    private let baseDt: Double = 1.0 / 60.0
    private let maxTrailPoints = 90
    private var timer: Timer?
    private var config = GravitySimulator.Config.default

    // 世界尺寸（逻辑点），来自预设坐标系；视图按屏幕做缩放映射
    var worldWidth: Double = PresetCatalog.worldWidth
    var worldHeight: Double = PresetCatalog.worldHeight

    init() {
        load(PresetCatalog.all.first!)
    }

    func load(_ scene: Scene) {
        bodies = scene.bodies
        worldWidth = PresetCatalog.worldWidth
        worldHeight = PresetCatalog.worldHeight
        rebuildTrails()
    }

    func clear() {
        bodies = []
        trails = []
    }

    func toggleRunning() {
        isRunning.toggle()
    }

    // 拖拽发射：起点为位置，拖拽向量为初速度（缩放后）
    func launchBody(at point: CGPoint, velocity: CGPoint, mass: Double = 60, radius: Double = 8, colorIndex: Int = 1) {
        let scale = 2.2
        let b = Body(x: Double(point.x), y: Double(point.y),
                     vx: Double(velocity.x) * scale, vy: Double(velocity.y) * scale,
                     mass: mass, radius: radius, colorIndex: colorIndex)
        bodies.append(b)
        trails.append([])
    }

    func startTimer() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: baseDt, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        // 加入 common 模式，避免滚动/拖拽时暂停物理
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        guard isRunning, !bodies.isEmpty else { return }
        let dt = baseDt * timeScale / Double(substeps)
        for _ in 0..<substeps {
            bodies = GravitySimulator.integrate(bodies, dt: dt, config: config, gravityScale: gravityScale)
        }
        updateTrails()
    }

    private func rebuildTrails() {
        trails = bodies.map { _ in [] }
    }

    private func updateTrails() {
        guard showTrails else {
            trails = bodies.map { _ in [] }
            return
        }
        // 按当前 bodies 顺序维护拖尾（合并后数量会变，重新对齐）
        var newTrails: [[CGPoint]] = []
        for b in bodies {
            var t = (trails.first { trail in
                trail.last.map { last in
                    abs(last.x - CGFloat(b.x)) < 1 && abs(last.y - CGFloat(b.y)) < 1
                } ?? false
            }) ?? []
            t.append(CGPoint(x: b.x, y: b.y))
            if t.count > maxTrailPoints { t.removeFirst(t.count - maxTrailPoints) }
            newTrails.append(t)
        }
        trails = newTrails
    }
}
