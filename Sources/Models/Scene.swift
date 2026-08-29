import Foundation

// 可命名的场景：一组天体 + 元信息，可保存到画廊或从预设加载。
// key 用作深链接 scene/{key} 的标识，必须为 ASCII slug 以保证 URL 安全。
struct Scene: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    var key: String
    var name: String
    var subtitle: String
    var bodies: [Body]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        key: String,
        name: String,
        subtitle: String = "",
        bodies: [Body],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.key = key
        self.name = name
        self.subtitle = subtitle
        self.bodies = bodies
        self.createdAt = createdAt
    }
}
