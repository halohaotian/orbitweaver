import SwiftUI

// 沙盒主屏：实时引力画布。世界坐标系 400x800，按屏幕短边居中缩放映射。
// 拖拽 = 发射新天体（起点为位置，拖拽向量为初速度）。
struct SandboxView: View {
    @EnvironmentObject var model: SandboxModel
    @ObservedObject var settings: SettingsStore
    @Binding var path: [Route]

    @State private var dragStart: CGPoint?
    @State private var dragCurrent: CGPoint?
    @State private var showControls = true
    @State private var nextColor = 1

    var body: some View {
        GeometryReader { geo in
            let transform = worldTransform(in: geo.size)
            ZStack {
                // 背景：深空渐变
                LinearGradient(colors: [Theme.backgroundTop, Theme.backgroundBottom],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                canvas(transform: transform, size: geo.size)

                if let s = dragStart, let c = dragCurrent {
                    launchArrow(from: s, to: c, transform: transform)
                }

                VStack {
                    if showControls { header }
                    Spacer()
                    if showControls { controlBar }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showControls.toggle() } label: {
                        Image(systemName: showControls ? "eye.slash" : "eye")
                    }.accessibilityLabel("Toggle controls")
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { path.append(.presets) } label: {
                        Image(systemName: "sparkles")
                    }.accessibilityLabel("Presets")
                    Button { path.append(.gallery) } label: {
                        Image(systemName: "square.grid.2x2")
                    }.accessibilityLabel("Gallery")
                    Button { path.append(.settings) } label: {
                        Image(systemName: "slider.horizontal.3")
                    }.accessibilityLabel("Settings")
                }
            }
            .onAppear {
                bindSettings()
                model.startTimer()
            }
            .onDisappear { model.stopTimer() }
            // 设置 <-> 模型 双向同步：沙盒滑块改模型（实时物理）并回写持久化设置；
            // 设置屏改设置则同步进模型。@AppStorage 的 $ 是 Binding 不是 Publisher，
            // 因此用 onChange(value) 而非 onReceive(publisher)。
            .onChange(of: model.timeScale) { _, v in settings.timeScale = v }
            .onChange(of: model.gravityScale) { _, v in settings.gravityScale = v }
            .onChange(of: settings.timeScale) { _, v in model.timeScale = v }
            .onChange(of: settings.gravityScale) { _, v in model.gravityScale = v }
            .onChange(of: settings.showTrails) { _, v in model.showTrails = v }
            .onChange(of: settings.glow) { _, v in model.glow = v }
        }
        .navigationTitle("OrbitWeaver")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }

    // 世界坐标 -> 屏幕坐标的缩放与居中
    private func worldTransform(in size: CGSize) -> CGAffineTransform {
        let pad: CGFloat = 24
        let w = max(size.width - pad * 2, 1)
        let h = max(size.height - pad * 2, 1)
        let scale = min(w / CGFloat(model.worldWidth), h / CGFloat(model.worldHeight))
        let offsetX = (size.width - CGFloat(model.worldWidth) * scale) / 2
        let offsetY = (size.height - CGFloat(model.worldHeight) * scale) / 2
        return CGAffineTransform(translationX: offsetX, y: offsetY)
            .scaledBy(x: scale, y: scale)
    }

    private func canvas(transform: CGAffineTransform, size: CGSize) -> some View {
        Canvas { ctx, _ in
            if settings.showGrid { drawGrid(ctx: ctx, transform: transform) }
            // 拖尾
            if model.showTrails {
                for trail in model.trails where trail.count > 1 {
                    var path = Path()
                    let mapped = trail.map { $0.applying(transform) }
                    path.addLines(mapped)
                    let first = mapped.first ?? .zero
                    let last = mapped.last ?? .zero
                    // 渐变拖尾：从透明到天体色
                    let color = colorOf(trailIndex: trail)
                    ctx.stroke(path, with: .linearGradient(
                        Gradient(colors: [color.opacity(0.0), color.opacity(0.85)]),
                        startPoint: first, endPoint: last),
                        lineWidth: 2)
                }
            }
            // 天体（带辉光）
            for body in model.bodies {
                let center = CGPoint(x: body.x, y: body.y).applying(transform)
                let screenScale = transform.a // 缩放因子
                let r = max(body.radius * screenScale, 2)
                let color = Theme.color(for: body.colorIndex)
                if model.glow {
                    let glowRect = CGRect(x: center.x - r * 3, y: center.y - r * 3,
                                          width: r * 6, height: r * 6)
                    // 径向渐变中心须为 CGPoint（此处的局部常量 center 即天体屏幕中心）
                    ctx.fill(Path(ellipseIn: glowRect),
                             with: .radialGradient(Gradient(colors: [color.opacity(0.5), color.opacity(0)]),
                                                   center: CGPoint(x: center.x, y: center.y),
                                                   startRadius: 0, endRadius: r * 3))
                }
                let bodyRect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: bodyRect),
                         with: .radialGradient(Gradient(colors: [.white, color]),
                                               center: CGPoint(x: center.x, y: center.y),
                                               startRadius: 0, endRadius: r))
            }
        }
        .gesture(launchGesture(transform: transform))
        .accessibilityLabel("Gravity canvas. Drag to launch a new body.")
    }

    // 根据拖尾末点近似匹配天体颜色
    private func colorOf(trailIndex: [CGPoint]) -> Color {
        guard let last = trailIndex.last,
              let body = model.bodies.min(by: {
                  hypot($0.x - Double(last.x), $0.y - Double(last.y)) <
                  hypot($1.x - Double(last.x), $1.y - Double(last.y))
              }) else { return .white }
        return Theme.color(for: body.colorIndex)
    }

    private func drawGrid(ctx: GraphicsContext, transform: CGAffineTransform) {
        var gridPath = Path()
        let step: CGFloat = 40
        var x: CGFloat = 0
        while x <= CGFloat(model.worldWidth) {
            var p = Path()
            p.move(to: CGPoint(x: Double(x), y: 0).applying(transform))
            p.addLine(to: CGPoint(x: Double(x), y: model.worldHeight).applying(transform))
            gridPath.addPath(p)
            x += step
        }
        var y: CGFloat = 0
        while y <= CGFloat(model.worldHeight) {
            var p = Path()
            p.move(to: CGPoint(x: 0, y: Double(y)).applying(transform))
            p.addLine(to: CGPoint(x: model.worldWidth, y: Double(y)).applying(transform))
            gridPath.addPath(p)
            y += step
        }
        ctx.stroke(gridPath, with: .color(.white.opacity(0.05)), lineWidth: 1)
    }

    private func launchGesture(transform: CGAffineTransform) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                if dragStart == nil { dragStart = value.startLocation }
                dragCurrent = value.location
            }
            .onEnded { value in
                guard let start = dragStart else { return }
                let worldStart = start.applying(transform.inverted())
                let velocity = CGVector(dx: value.location.x - start.x, dy: value.location.y - start.y)
                model.launchBody(at: worldStart, velocity: CGPoint(x: velocity.dx, y: velocity.dy),
                                 colorIndex: nextColor)
                nextColor = (nextColor + 1) % 6
                dragStart = nil
                dragCurrent = nil
            }
    }

    private func launchArrow(from start: CGPoint, to end: CGPoint, transform: CGAffineTransform) -> some View {
        Path { p in
            p.move(to: start)
            p.addLine(to: end)
        }
        .stroke(Theme.accent.opacity(0.9), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        .shadow(color: Theme.accent.opacity(0.6), radius: 6)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Gravity Sandbox")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text("Drag across the canvas to fling a new body into orbit.")
                .font(.subheadline)
                .foregroundStyle(Theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var controlBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 18) {
                actionButton(systemName: model.isRunning ? "pause.fill" : "play.fill",
                             label: model.isRunning ? "Pause" : "Play") {
                    model.toggleRunning()
                }
                actionButton(systemName: "trash", label: "Clear") {
                    model.clear()
                }
                .sensoryFeedback(.impact(weight: .light), trigger: model.bodies.count)
            }
            // 绑定到模型（@Published），保证拖动滑块时物理实时变化
            sliderRow(title: "Time", value: $model.timeScale, range: 0.1...3.0, format: "%.1fx")
            sliderRow(title: "Gravity", value: $model.gravityScale, range: 0.2...2.5, format: "%.1fx")
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func actionButton(systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemName).font(.title3)
                Text(label).font(.caption)
            }
            .foregroundStyle(.white)
            .frame(width: 72, height: 56)
            .background(Theme.accent.opacity(0.18), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .medium), trigger: label)
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        HStack {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.secondaryText).frame(width: 64, alignment: .leading)
            Slider(value: value, in: range)
            Text(String(format: format, value.wrappedValue))
                .font(.caption.monospacedDigit()).foregroundStyle(.white).frame(width: 44, alignment: .trailing)
        }
    }

    private func bindSettings() {
        model.timeScale = settings.timeScale
        model.gravityScale = settings.gravityScale
        model.showTrails = settings.showTrails
        model.glow = settings.glow
    }
}
