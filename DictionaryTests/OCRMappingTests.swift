import CoreGraphics
import XCTest
@testable import Dictionary

final class OCRMappingTests: XCTestCase {
    func testVisionBoxMapsToProvidedDisplayedImageFrame() {
        let mapper = OCRCoordinateMapper()
        let visionBox = CGRect(x: 0.25, y: 0.25, width: 0.50, height: 0.25)
        let rect = mapper.mapVisionBox(
            visionBox,
            imageSize: CGSize(width: 1000, height: 500),
            displayedImageFrame: CGRect(x: 10, y: 20, width: 200, height: 100)
        )
        XCTAssertEqual(rect.origin.x, 60, accuracy: 0.01)
        XCTAssertEqual(rect.origin.y, 70, accuracy: 0.01)
        XCTAssertEqual(rect.width, 100, accuracy: 0.01)
        XCTAssertEqual(rect.height, 25, accuracy: 0.01)
    }

    func testVisionBoxMapsWithinAspectFitFrameForMismatchedContainer() {
        let mapper = OCRCoordinateMapper()
        let visionBox = CGRect(x: 0.25, y: 0.25, width: 0.50, height: 0.25)
        let rect = mapper.mapVisionBox(
            visionBox,
            imageSize: CGSize(width: 400, height: 200),
            containerSize: CGSize(width: 200, height: 200)
        )

        XCTAssertEqual(rect.origin.x, 50, accuracy: 0.01)
        XCTAssertEqual(rect.origin.y, 100, accuracy: 0.01)
        XCTAssertEqual(rect.width, 100, accuracy: 0.01)
        XCTAssertEqual(rect.height, 25, accuracy: 0.01)
    }
}
