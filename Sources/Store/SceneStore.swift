import Foundation

// 场景持久化：把 Scene 以 JSON 文件存到指定目录（默认 App Support）。
// 文件名 = {key}.json，key 相同则覆盖。提供加载全部/单个/删除接口。
// 用注入的 FileManager/目录，便于单元测试使用临时目录。
final class SceneStore {
    let directory: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(directory: URL, fileManager: FileManager = .default) throws {
        self.fileManager = fileManager
        self.directory = directory
        // 目录不存在则创建（含父目录），ExFAT 上 mkdir 同样适用
        if !fileManager.fileExists(atPath: directory.path) {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = enc
        self.decoder = JSONDecoder()
    }

    private func url(forKey key: String) -> URL {
        // 过滤非法文件名字符，避免 key 注入路径
        let safe = key.replacingOccurrences(of: "/", with: "_")
        return directory.appendingPathComponent("\(safe).json")
    }

    @discardableResult
    func save(_ scene: Scene) throws -> URL {
        let data = try encoder.encode(scene)
        let target = url(forKey: scene.key)
        try data.write(to: target, options: .atomic)
        return target
    }

    func loadAll() -> [Scene] {
        guard let urls = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter({ $0.pathExtension == "json" }) else {
            return []
        }
        return urls.compactMap { load(file: $0) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func load(key: String) -> Scene? {
        load(file: url(forKey: key))
    }

    private func load(file: URL) -> Scene? {
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? decoder.decode(Scene.self, from: data)
    }

    func delete(key: String) throws {
        let target = url(forKey: key)
        if fileManager.fileExists(atPath: target.path) {
            try fileManager.removeItem(at: target)
        }
    }

    func deleteAll() throws {
        let urls = (try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        for u in urls where u.pathExtension == "json" {
            try? fileManager.removeItem(at: u)
        }
    }

    // 默认存储目录：App Support/OrbitWeaver/Scenes（容器内、随 App 卸载清除）
    static func defaultDirectory() throws -> URL {
        let fm = FileManager.default
        let base = try fm.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        return base.appendingPathComponent("OrbitWeaver/Scenes", isDirectory: true)
    }
}
