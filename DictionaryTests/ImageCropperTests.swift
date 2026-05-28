import CoreGraphics
import XCTest
@testable import Dictionary

final class ImageCropperTests: XCTestCase {
    func testVisionBoxConvertsToPixelCropRect() {
        let cropper = ImageCropper()
        let box = CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.25)

        let rect = cropper.pixelCropRect(
            forVisionBox: box,
            imageSize: CGSize(width: 1000, height: 500)
        )

        XCTAssertEqual(rect.origin.x, 250, accuracy: 0.01)
        XCTAssertEqual(rect.origin.y, 250, accuracy: 0.01)
        XCTAssertEqual(rect.width, 500, accuracy: 0.01)
        XCTAssertEqual(rect.height, 125, accuracy: 0.01)
    }
}
