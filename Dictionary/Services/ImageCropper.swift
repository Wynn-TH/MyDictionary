import CoreGraphics
import UIKit

struct ImageCropper {
    func pixelCropRect(forVisionBox box: CGRect, imageSize: CGSize) -> CGRect {
        CGRect(
            x: box.minX * imageSize.width,
            y: (1 - box.maxY) * imageSize.height,
            width: box.width * imageSize.width,
            height: box.height * imageSize.height
        )
    }

    func crop(image: UIImage, visionBox: CGRect, padding: CGFloat = 12) -> UIImage? {
        guard let cgImage = image.cgImage else {
            return nil
        }

        let imageSize = CGSize(width: cgImage.width, height: cgImage.height)
        let imageBounds = CGRect(origin: .zero, size: imageSize)
        let baseRect = pixelCropRect(forVisionBox: visionBox, imageSize: imageSize)
        guard !baseRect.isNull, !baseRect.isEmpty, baseRect.width > 0, baseRect.height > 0 else {
            return nil
        }

        let paddedRect = baseRect.insetBy(dx: -padding, dy: -padding)
        guard let cropRect = integralRect(paddedRect.intersection(imageBounds), clampedTo: imageBounds) else {
            return nil
        }

        guard let cropped = cgImage.cropping(to: cropRect) else {
            return nil
        }

        return UIImage(cgImage: cropped, scale: image.scale, orientation: image.imageOrientation)
    }

    private func integralRect(_ rect: CGRect, clampedTo bounds: CGRect) -> CGRect? {
        guard !rect.isNull, !rect.isEmpty, rect.width > 0, rect.height > 0 else {
            return nil
        }

        let minX = max(bounds.minX, floor(rect.minX))
        let minY = max(bounds.minY, floor(rect.minY))
        let maxX = min(bounds.maxX, ceil(rect.maxX))
        let maxY = min(bounds.maxY, ceil(rect.maxY))

        guard maxX > minX, maxY > minY else {
            return nil
        }

        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}
