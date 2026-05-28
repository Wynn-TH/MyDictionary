import CoreGraphics
import UIKit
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

    func testCropReturnsImageWithExpectedPixelDimensions() throws {
        let cropper = ImageCropper()
        let image = makeTestImage(pixelSize: CGSize(width: 100, height: 80))

        let cropped = try XCTUnwrap(cropper.crop(
            image: image,
            visionBox: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5),
            padding: 0
        ))

        XCTAssertEqual(cropped.cgImage?.width, 50)
        XCTAssertEqual(cropped.cgImage?.height, 40)
    }

    func testCropPreservesImageScaleAndOrientation() throws {
        let cropper = ImageCropper()
        let baseImage = makeTestImage(pixelSize: CGSize(width: 100, height: 80))
        let cgImage = try XCTUnwrap(baseImage.cgImage)
        let image = UIImage(cgImage: cgImage, scale: 2, orientation: .left)

        let cropped = try XCTUnwrap(cropper.crop(
            image: image,
            visionBox: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0.5),
            padding: 0
        ))

        XCTAssertEqual(cropped.scale, 2)
        XCTAssertEqual(cropped.imageOrientation, .left)
    }

    func testCropReturnsNilForOutOfImageBox() {
        let cropper = ImageCropper()
        let image = makeTestImage(pixelSize: CGSize(width: 100, height: 80))

        let cropped = cropper.crop(
            image: image,
            visionBox: CGRect(x: 1.5, y: 1.5, width: 0.1, height: 0.1),
            padding: 0
        )

        XCTAssertNil(cropped)
    }

    func testCropReturnsNilForZeroWidthOrHeightBoxBeforePadding() {
        let cropper = ImageCropper()
        let image = makeTestImage(pixelSize: CGSize(width: 100, height: 80))

        let zeroWidthCrop = cropper.crop(
            image: image,
            visionBox: CGRect(x: 0.25, y: 0.25, width: 0, height: 0.5),
            padding: 12
        )
        let zeroHeightCrop = cropper.crop(
            image: image,
            visionBox: CGRect(x: 0.25, y: 0.25, width: 0.5, height: 0),
            padding: 12
        )

        XCTAssertNil(zeroWidthCrop)
        XCTAssertNil(zeroHeightCrop)
    }

    func testEdgeCropWithPaddingClampsToBounds() throws {
        let cropper = ImageCropper()
        let image = makeTestImage(pixelSize: CGSize(width: 100, height: 80))

        let cropped = try XCTUnwrap(cropper.crop(
            image: image,
            visionBox: CGRect(x: 0, y: 0, width: 0.1, height: 0.1),
            padding: 12
        ))

        XCTAssertEqual(cropped.cgImage?.width, 22)
        XCTAssertEqual(cropped.cgImage?.height, 20)
    }

    private func makeTestImage(pixelSize: CGSize) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: pixelSize, format: format)

        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: pixelSize))
        }
    }
}
