import SwiftUI

// 关于屏：应用介绍、玩法指引与版本信息。纯离线工具，无任何网络/隐私敏感行为。
struct AboutView: View {
    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                iconBlock
                Text("OrbitWeaver")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("A premium, ad-free gravity sandbox and orbital art studio.")
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.secondaryText)
                    .padding(.horizontal, 12)

                howToPlay
                tips
                credits
            }
            .padding(20)
        }
        .background(SpaceBackground())
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var iconBlock: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Theme.palette[3], Theme.palette[2]],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 96, height: 96)
            Image(systemName: "circle.hexagonpath.fill")
                .font(.system(size: 48))
                .foregroundStyle(.white)
        }
        .shadow(color: Theme.palette[3].opacity(0.6), radius: 16)
    }

    private var howToPlay: some View {
        card(title: "How to Play", systemImage: "hand.draw") {
            infoRow("1", "Drag across the canvas to fling a new body into orbit.")
            infoRow("2", "The drag direction sets the launch velocity.")
            infoRow("3", "Use Play/Pause to freeze the dance, Clear to start over.")
        }
    }

    private var tips: some View {
        card(title: "Tips", systemImage: "sparkles") {
            infoRow("•", "Open Presets for hand-tuned scenarios.")
            infoRow("•", "Save your favorite arrangements in the Gallery.")
            infoRow("•", "Slow down Time to appreciate delicate orbits.")
        }
    }

    private var credits: some View {
        card(title: "Details", systemImage: "info.circle") {
            HStack {
                Text("Version")
                Spacer()
                Text(appVersion).foregroundStyle(Theme.secondaryText)
            }
            HStack {
                Text("Made for")
                Spacer()
                Text("Curious minds").foregroundStyle(Theme.secondaryText)
            }
        }
    }

    private func card<C: View>(title: String, systemImage: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(Theme.accent)
            content()
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.panelBorder, lineWidth: 1))
    }

    private func infoRow(_ bullet: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(bullet).foregroundStyle(Theme.accent).frame(width: 18, alignment: .leading)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
    }
}
