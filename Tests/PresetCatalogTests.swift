import XCTest
@testable import OrbitWeaver

// 预设目录单测：保证 key 唯一、为 ASCII slug、find 可达，且每个预设都有天体。
final class PresetCatalogTests: XCTestCase {

    func testAllPresetsNonEmpty() {
        XCTAssertFalse(PresetCatalog.all.isEmpty)
        for scene in PresetCatalog.all {
            XCTAssertFalse(scene.bodies.isEmpty, "预设 \(scene.key) 不应为空")
        }
    }

    func testKeysAreUnique() {
        let keys = PresetCatalog.all.map(\.key)
        XCTAssertEqual(keys.count, Set(keys).count, "预设 key 必须唯一")
    }

    func testKeysAreASCIISlugs() {
        // key 用作深链接 scene/{key}，必须为 ASCII，便于 URL 安全
        let ascii = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
        for key in PresetCatalog.all.map(\.key) {
            XCTAssertTrue(key.unicodeScalars.allSatisfy { ascii.contains($0) },
                          "key \(key) 必须为 ASCII slug")
        }
    }

    func testFindReturnsCorrectPreset() {
        for scene in PresetCatalog.all {
            let found = PresetCatalog.find(key: scene.key)
            XCTAssertEqual(found?.key, scene.key)
            XCTAssertEqual(found?.name, scene.name)
        }
    }

    func testFindUnknownReturnsNil() {
        XCTAssertNil(PresetCatalog.find(key: "no-such-preset"))
    }

    func testWorldDimensionsPositive() {
        XCTAssertGreaterThan(PresetCatalog.worldWidth, 0)
        XCTAssertGreaterThan(PresetCatalog.worldHeight, 0)
    }
}
