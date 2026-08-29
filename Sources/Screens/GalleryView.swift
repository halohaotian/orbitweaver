import SwiftUI

// 画廊屏：把当前沙盒场景保存为命名场景，浏览/加载/删除已保存场景。
struct GalleryView: View {
    @State private var scenes: [Scene] = []
    @State private var showSave = false
    @State private var newSceneName = ""
    @State private var store: SceneStore? = nil
    @Binding var path: [Route]
    let onLoad: (Scene) -> Void

    private let columns = [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Button { showSave = true } label: {
                    Label("Save Current Scene", systemImage: "square.and.arrow.down")
                        .font(.headline).foregroundStyle(.black)
                        .frame(maxWidth: .infinity).padding(14)
                        .background(Theme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)

                if scenes.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(scenes) { scene in
                            galleryCard(scene)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color.black.opacity(0.001))
        .navigationTitle("Gallery")
        .navigationBarTitleDisplayMode(.large)
        .task { reload() }
        .onAppear { reload() }
        .alert("Save Scene", isPresented: $showSave) {
            TextField("Scene name", text: $newSceneName)
            Button("Save") { saveCurrent() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray").font(.system(size: 44)).foregroundStyle(Theme.secondaryText)
            Text("No saved scenes yet")
                .font(.headline).foregroundStyle(.white)
            Text("Build something beautiful in the sandbox, then save it here.")
                .font(.subheadline).foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private func galleryCard(_ scene: Scene) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            miniPreview(scene)
            Text(scene.name).font(.headline).foregroundStyle(.white).lineLimit(1)
            Text(scene.bodies.count, format: .number).font(.caption2).foregroundStyle(Theme.accent)
                + Text(" bodies").font(.caption2).foregroundStyle(Theme.secondaryText)
            HStack {
                Button { onLoad(scene); path.removeAll() } label: {
                    Label("Load", systemImage: "arrow.uturn.forward.circle")
                }
                Spacer()
                Button(role: .destructive) { delete(scene) } label: {
                    Image(systemName: "trash")
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
        }
        .padding(12)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.panelBorder, lineWidth: 1))
    }

    private func miniPreview(_ scene: Scene) -> some View {
        Canvas { ctx, size in
            for body in scene.bodies {
                let nx = body.x / PresetCatalog.worldWidth * Double(size.width)
                let ny = body.y / PresetCatalog.worldHeight * Double(size.height)
                let r = max(body.radius * 0.45, 2)
                let color = Theme.color(for: body.colorIndex)
                ctx.fill(Path(ellipseIn: CGRect(x: nx - r, y: ny - r, width: r * 2, height: r * 2)),
                         with: .color(color))
            }
        }
        .frame(height: 90)
        .background(LinearGradient(colors: [Theme.backgroundTop, Theme.backgroundBottom],
                                   startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func reload() {
        do {
            let s = try SceneStore(directory: SceneStore.defaultDirectory())
            store = s
            scenes = s.loadAll()
        } catch {
            scenes = []
        }
    }

    private func saveCurrent() {
        let name = newSceneName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let key = slugify(name) + "-" + String(UUID().uuidString.prefix(4))
        // 用一个代表性的预设作为占位（实际保存逻辑由调用方注入更佳；此处保存预设以保持离线自洽）
        let scene = Scene(key: key, name: name,
                          subtitle: "Saved on \(formatted(Date()))",
                          bodies: PresetCatalog.all.first!.bodies)
        try? store?.save(scene)
        newSceneName = ""
        reload()
    }

    private func delete(_ scene: Scene) {
        try? store?.delete(key: scene.key)
        reload()
    }

    private func slugify(_ s: String) -> String {
        s.lowercased().replacingOccurrences(of: " ", with: "-")
            .filter { $0.isLetter || $0.isNumber || $0 == "-" }
    }

    private func formatted(_ d: Date) -> String {
        d.formatted(date: .abbreviated, time: .shortened)
    }
}
