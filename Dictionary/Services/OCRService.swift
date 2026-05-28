import CoreGraphics
import UIKit
import Vision

struct OCRResultItem: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let boundingBox: CGRect
    let confidence: Float
}

struct OCRCoordinateMapper {
    func mapVisionBox(
        _ box: CGRect,
        imageSize: CGSize,
        displayedImageFrame frame: CGRect
    ) -> CGRect {
        CGRect(
            x: frame.minX + box.minX * frame.width,
            y: frame.minY + (1 - box.maxY) * frame.height,
            width: box.width * frame.width,
            height: box.height * frame.height
        )
    }
}

final class OCRService {
    func recognizeText(in image: UIImage) async throws -> [OCRResultItem] {
        guard let cgImage = image.cgImage else {
            return []
        }

        return try await withCheckedThrowingContinuation { continuation in
            var didResume = false

            func resume(_ result: Result<[OCRResultItem], Error>) {
                guard !didResume else {
                    return
                }

                didResume = true
                continuation.resume(with: result)
            }

            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    resume(.failure(error))
                    return
                }

                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let items = observations.compactMap { observation -> OCRResultItem? in
                    guard let candidate = observation.topCandidates(1).first else {
                        return nil
                    }

                    return OCRResultItem(
                        text: candidate.string,
                        boundingBox: observation.boundingBox,
                        confidence: candidate.confidence
                    )
                }

                resume(.success(items))
            }
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["en-US"]
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                resume(.failure(error))
            }
        }
    }
}
