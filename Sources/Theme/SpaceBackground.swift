import SwiftUI

// 复用的深空背景：与沙盒主屏一致的渐变，保证全 App 视觉统一。
// 忽略安全区，使色彩铺满整屏，强化“宇宙”沉浸感。
struct SpaceBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Theme.backgroundTop, Theme.backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
