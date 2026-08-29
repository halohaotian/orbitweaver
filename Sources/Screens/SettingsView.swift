import SwiftUI

// 设置屏：调整显示与模拟参数（持久化到 UserDefaults），并入口到“关于”。
// 所有文案为英文；不含任何定价信息（定价仅属于 App Store Connect 展示）。
struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @Binding var path: [Route]
    @State private var showResetConfirm = false

    var body: some View {
        Form {
            Section {
                Toggle("Show Trails", isOn: $settings.showTrails)
                Toggle("Glow", isOn: $settings.glow)
                Toggle("Reference Grid", isOn: $settings.showGrid)
            } header: {
                Text("Display")
            } footer: {
                Text("Trails draw each body's recent path. Glow adds a soft halo. Grid shows the simulation bounds.")
            }

            Section {
                sliderRow(title: "Time Speed", value: $settings.timeScale, range: 0.1...3.0, format: "%.1fx")
                sliderRow(title: "Gravity", value: $settings.gravityScale, range: 0.2...2.5, format: "%.1fx")
            } header: {
                Text("Simulation")
            } footer: {
                Text("Defaults are tuned for stable orbits. Extreme values may fling bodies off-screen.")
            }

            Section {
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label("Reset All Settings", systemImage: "arrow.counterclockwise")
                }
                Button {
                    path.append(.about)
                } label: {
                    Label("About OrbitWeaver", systemImage: "info.circle")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(SpaceBackground())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .alert("Reset Settings?", isPresented: $showResetConfirm) {
            Button("Reset", role: .destructive) { settings.reset() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This restores the default trails, glow, grid, time and gravity values. Your saved scenes are not affected.")
        }
    }

    // 包进单一 VStack 表达式，满足 some View 的隐式返回要求
    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, value.wrappedValue))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.accent)
            }
            Slider(value: value, in: range)
                .tint(Theme.accent)
        }
    }
}
