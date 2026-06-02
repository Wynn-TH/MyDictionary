import CoreGraphics
import Foundation
import UIKit
import Vision

struct OCRResultItem: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let boundingBox: CGRect
    let confidence: Float
}

struct OCRSelectableWord: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let sourceItem: OCRResultItem
}

enum OCRTextTokenizer {
    static func selectableWords(from items: [OCRResultItem]) -> [OCRSelectableWord] {
        var words: [OCRSelectableWord] = []
        var seen: Set<String> = []

        for item in items {
            for word in WordInputParser.extractWords(from: item.text) {
                guard word.count >= 2,
                      seen.insert(word).inserted else {
                    continue
                }

                words.append(OCRSelectableWord(text: word, sourceItem: item))
            }
        }

        return words
    }
}

struct OCRCoordinateMapper {
    func aspectFitFrame(imageSize: CGSize, containerSize: CGSize) -> CGRect {
        guard imageSize.width > 0,
              imageSize.height > 0,
              containerSize.width > 0,
              containerSize.height > 0 else {
            return .zero
        }

        let scale = min(containerSize.width / imageSize.width, containerSize.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)

        return CGRect(
            x: (containerSize.width - size.width) / 2,
            y: (containerSize.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }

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

    func mapVisionBox(
        _ box: CGRect,
        imageSize: CGSize,
        containerSize: CGSize
    ) -> CGRect {
        mapVisionBox(
            box,
            imageSize: imageSize,
            displayedImageFrame: aspectFitFrame(imageSize: imageSize, containerSize: containerSize)
        )
    }
}

final class OCRService {
    func recognizeText(in image: UIImage) async throws -> [OCRResultItem] {
        guard let cgImage = image.cgImage else {
            return []
        }

        return try await withCheckedThrowingContinuation { continuation in
            let resumeLock = NSLock()
            var didResume = false

            func resume(_ result: Result<[OCRResultItem], Error>) {
                resumeLock.lock()
                defer { resumeLock.unlock() }

                guard !didResume else {
                    return
                }

                didResume = true
                continuation.resume(with: result)
            }

            DispatchQueue.global(qos: .userInitiated).async {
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
}
