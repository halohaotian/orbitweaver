import Foundation

// 深链接路由枚举：orbitweaver://scheme 的全部可导航目标。
// scene 带关联值 key，用于从画廊/预设加载指定场景。
enum Route: Hashable, Equatable {
    case sandbox
    case presets
    case gallery
    case settings
    case about
    case scene(String)
}

// 路由解析器：把 URL 字符串解析为 Route。纯逻辑、可单元测试。
// 支持两种输入：完整 URL（orbitweaver://presets）与裸路径（presets / scene/foo），
// 后者用于 DEBUG 启动参数注入（simctl openurl 在部分模拟器版本会跳过自定义 scheme）。
enum Router {
    static let scheme = "orbitweaver"

    static func parse(_ urlString: String) -> Route? {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // 去掉 scheme 前缀，统一成 path 处理
        var path = trimmed
        if let colon = path.range(of: "://") {
            let after = path[colon.upperBound...]
            // 去掉 authority 后的 path（自定义 scheme 的 host 即第一段）
            path = String(after)
        } else if path.contains("://") == false, path.hasPrefix("\(scheme):") {
            path.removeFirst(scheme.count + 1)
        }

        // 去掉开头的斜杠
        while path.hasPrefix("/") { path.removeFirst() }
        // 去掉 query/fragment
        if let q = path.firstIndex(of: "?") { path = String(path[..<q]) }
        if let f = path.firstIndex(of: "#") { path = String(path[..<f]) }

        let segments = path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard let first = segments.first?.lowercased() else { return nil }

        switch first {
        case "sandbox": return .sandbox
        case "presets": return .presets
        case "gallery": return .gallery
        case "settings": return .settings
        case "about": return .about
        case "scene":
            // scene/{key}：必须带 key，空 key 视为非法
            let key = segments.count >= 2 ? segments[1] : ""
            guard !key.isEmpty else { return nil }
            return .scene(key)
        default:
            return nil
        }
    }

    static func parse(_ url: URL) -> Route? {
        parse(url.absoluteString)
    }

    // 反向：把 Route 转成可分享的 URL 字符串
    static func url(for route: Route) -> String {
        switch route {
        case .sandbox: return "\(scheme)://sandbox"
        case .presets: return "\(scheme)://presets"
        case .gallery: return "\(scheme)://gallery"
        case .settings: return "\(scheme)://settings"
        case .about: return "\(scheme)://about"
        case .scene(let key): return "\(scheme)://scene/\(key)"
        }
    }
}
