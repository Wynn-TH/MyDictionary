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

    func testTextTokenizerCreatesDedupedSelectableWordsFromOCRLines() {
        let first = OCRResultItem(
            text: "The apple apple, 123",
            boundingBox: CGRect(x: 0, y: 0, width: 1, height: 0.2),
            confidence: 0.9
        )
        let second = OCRResultItem(
            text: "banana-tree the",
            boundingBox: CGRect(x: 0, y: 0.3, width: 1, height: 0.2),
            confidence: 0.8
        )

        let words = OCRTextTokenizer.selectableWords(from: [first, second])

        XCTAssertEqual(words.map(\.text), ["the", "apple", "banana-tree"])
        XCTAssertEqual(words.map(\.sourceItem.id), [first.id, first.id, second.id])
    }

    func testPreviewHeightCropsFromExpandedToCollapsedAsWordListScrolls() {
        let expanded: CGFloat = 330
        let collapsed: CGFloat = 140

        XCTAssertEqual(
            OCRPreviewLayout.previewHeight(scrollOffset: 0, expandedHeight: expanded, collapsedHeight: collapsed),
            330,
            accuracy: 0.01
        )
        XCTAssertEqual(
            OCRPreviewLayout.previewHeight(scrollOffset: 80, expandedHeight: expanded, collapsedHeight: collapsed),
            250,
            accuracy: 0.01
        )
        XCTAssertEqual(
            OCRPreviewLayout.previewHeight(scrollOffset: 500, expandedHeight: expanded, collapsedHeight: collapsed),
            140,
            accuracy: 0.01
        )
    }
}
