import SwiftUI

// 预设屏：展示精选场景卡片，点击加载进沙盒并跳转。
struct PresetsView: View {
    @Binding var path: [Route]
    let onPick: (Scene) -> Void

    private let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(PresetCatalog.all) { scene in
                    Button {
                        onPick(scene)
                    } label: {
                        presetCard(scene)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(Color.black.opacity(0.001))
        .navigationTitle("Presets")
        .navigationBarTitleDisplayMode(.large)
    }

    private func presetCard(_ scene: Scene) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            presetPreview(scene)
            Text(scene.name)
                .font(.headline).foregroundStyle(.white)
            Text(scene.subtitle)
                .font(.caption).foregroundStyle(Theme.secondaryText)
                .lineLimit(2)
            Text("\(scene.bodies.count) bodies")
                .font(.caption2).foregroundStyle(Theme.accent)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.panelBorder, lineWidth: 1))
    }

    // 用静态 Canvas 预览每个预设的天体布局
    private func presetPreview(_ scene: Scene) -> some View {
        Canvas { ctx, size in
            for body in scene.bodies {
                let nx = body.x / PresetCatalog.worldWidth * Double(size.width)
                let ny = body.y / PresetCatalog.worldHeight * Double(size.height)
                let r = max(body.radius * 0.5, 2.5)
                let color = Theme.color(for: body.colorIndex)
                // 径向渐变中心必须是 CGPoint（.center 是 UnitPoint，类型不匹配）
                let core = CGPoint(x: nx, y: ny)
                let rect = CGRect(x: nx - r * 2, y: ny - r * 2, width: r * 4, height: r * 4)
                ctx.fill(Path(ellipseIn: rect),
                         with: .radialGradient(Gradient(colors: [color.opacity(0.6), color.opacity(0)]),
                                               center: core, startRadius: 0, endRadius: r * 2))
                let coreRect = CGRect(x: nx - r, y: ny - r, width: r * 2, height: r * 2)
                ctx.fill(Path(ellipseIn: coreRect), with: .color(color))
            }
        }
        .frame(height: 120)
        .background(LinearGradient(colors: [Theme.backgroundTop, Theme.backgroundBottom],
                                   startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
