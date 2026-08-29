import SwiftUI

// 全局设计令牌：深空主题配色 + 天体调色板。
// 面向美国/全球英文市场，纯离线工具，无任何网络/隐私敏感操作。
enum Theme {
    // 背景渐变：从近黑深紫到深蓝，营造宇宙纵深感
    static let backgroundTop = Color(red: 0.04, green: 0.03, blue: 0.10)
    static let backgroundBottom = Color(red: 0.01, green: 0.02, blue: 0.06)
    static let panel = Color.white.opacity(0.06)
    static let panelBorder = Color.white.opacity(0.12)
    static let accent = Color(red: 1.00, green: 0.82, blue: 0.48)   // 暖金强调色
    static let secondaryText = Color.white.opacity(0.62)

    // 天体发光调色板（索引对应 Body.colorIndex）
    static let palette: [Color] = [
        Color(red: 1.00, green: 0.82, blue: 0.45), // 0 金色恒星
        Color(red: 0.43, green: 0.89, blue: 1.00), // 1 青色行星
        Color(red: 1.00, green: 0.48, blue: 0.85), // 2 品红星云
        Color(red: 0.69, green: 0.48, blue: 1.00), // 3 紫色巨星
        Color(red: 0.48, green: 1.00, blue: 0.78), // 4 翠绿世界
        Color(red: 1.00, green: 0.62, blue: 0.43), // 5 橙色矮星
        Color(red: 0.96, green: 0.96, blue: 1.00)  // 6 白色中子
    ]

    static func color(for index: Int) -> Color {
        palette[((index % palette.count) + palette.count) % palette.count]
    }
}
