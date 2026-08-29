import XCTest
@testable import OrbitWeaver

// 场景持久化单测：使用独立临时目录，避免污染真实 App Support。
final class SceneStoreTests: XCTestCase {
    private var dir: URL!
    private var store: SceneStore!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        store = try SceneStore(directory: dir)
    }

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.removeItem(at: dir)
        }
    }

    private func sample(_ key: String, _ name: String) -> Scene {
        Scene(key: key, name: name, subtitle: "test",
              bodies: [Body(x: 100, y: 100, mass: 10, radius: 5, colorIndex: 0)])
    }

    func testSaveAndLoadRoundtrip() throws {
        let original = sample("alpha", "Alpha")
        try store.save(original)
        let loaded = store.load(key: "alpha")
        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.name, "Alpha")
        XCTAssertEqual(loaded?.bodies.count, 1)
        XCTAssertEqual(loaded?.bodies.first?.mass, 10)
    }

    func testLoadAllSortedByName() throws {
        try store.save(sample("z", "Zebra"))
        try store.save(sample("a", "Apple"))
        try store.save(sample("m", "Mango"))
        let all = store.loadAll()
        XCTAssertEqual(all.count, 3)
        XCTAssertEqual(all.map(\.name), ["Apple", "Mango", "Zebra"])
    }

    func testOverwriteSameKey() throws {
        try store.save(sample("k", "First"))
        try store.save(sample("k", "Second"))
        let all = store.loadAll()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.name, "Second")
    }

    func testDeleteRemovesScene() throws {
        try store.save(sample("k", "To Delete"))
        try store.delete(key: "k")
        XCTAssertNil(store.load(key: "k"))
    }

    func testDeleteAllClearsDirectory() throws {
        try store.save(sample("a", "A"))
        try store.save(sample("b", "B"))
        try store.deleteAll()
        XCTAssertTrue(store.loadAll().isEmpty)
    }

    func testLoadMissingKeyReturnsNil() {
        XCTAssertNil(store.load(key: "does-not-exist"))
    }
}
