import UIKit
import XCTest
@testable import Dictionary

final class ImageFileStoreTests: XCTestCase {
    func testSaveAndLoadJPEGImage() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = ImageFileStore(rootDirectory: root)
        let image = UIImage(systemName: "book")!

        let path = try store.saveJPEG(image, folder: "originals", quality: 0.8)
        let loadedImage = store.loadImage(at: path)

        XCTAssertNotNil(loadedImage)
        XCTAssertTrue(FileManager.default.fileExists(atPath: path))
    }
}
