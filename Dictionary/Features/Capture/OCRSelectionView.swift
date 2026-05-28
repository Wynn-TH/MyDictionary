import SwiftUI
import SwiftData
import UIKit

struct OCRSelectionView: View {
    let image: UIImage

    @Environment(\.modelContext) private var modelContext

    @State private var recognizedItems: [OCRResultItem] = []
    @State private var selectedIDs: Set<UUID> = []
    @State private var isRecognizing = false
    @State private var hasRecognized = false
    @State private var errorMessage: String?
    @State private var saveMessage: String?

    private let coordinateMapper = OCRCoordinateMapper()
    private let imageStore = ImageFileStore()
    private let imageCropper = ImageCropper()
    private let dictionaryService = try? DictionaryService.bundled()

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                ForEach(recognizedItems) { item in
                    let mappedBox = coordinateMapper.mapVisionBox(
                        item.boundingBox,
                        imageSize: image.size,
                        containerSize: proxy.size
                    )

                    Button {
                        toggleSelection(for: item.id)
                    } label: {
                        Text(item.text)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .foregroundStyle(.black)
                            .background(selectedIDs.contains(item.id) ? Color.green.opacity(0.85) : Color.yellow.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                    .position(x: mappedBox.midX, y: mappedBox.midY)
                }
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 10) {
                    if isRecognizing {
                        ProgressView("正在识别文字...")
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }

                    if let saveMessage {
                        Text(saveMessage)
                            .font(.footnote)
                            .foregroundStyle(.green)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        saveSelectedWords()
                    } label: {
                        Text("保存选中的 \(selectedIDs.count) 个词")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedIDs.isEmpty)
                }
                .padding()
                .background(.regularMaterial)
            }
        }
        .task {
            await recognize()
        }
    }

    private func toggleSelection(for id: UUID) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }

    private func recognize() async {
        guard !hasRecognized, !isRecognizing else {
            return
        }

        hasRecognized = true
        isRecognizing = true
        errorMessage = nil
        saveMessage = nil

        do {
            let service = OCRService()
            recognizedItems = try await service.recognizeText(in: image)
        } catch {
            errorMessage = "文字识别失败，请换一张更清晰的图片。"
        }

        isRecognizing = false
    }

    private func saveSelectedWords() {
        let selectedItems = recognizedItems.filter { selectedIDs.contains($0.id) }
        guard !selectedItems.isEmpty else {
            return
        }

        errorMessage = nil
        saveMessage = nil

        do {
            let capturedImagePath = try imageStore.saveJPEG(image, folder: "originals")
            let savedItems = try selectedItems.map { item in
                let cropImagePath: String?
                if let crop = imageCropper.crop(image: image, visionBox: item.boundingBox) {
                    cropImagePath = try imageStore.saveJPEG(crop, folder: "crops")
                } else {
                    cropImagePath = nil
                }

                return SelectedWordSavePayload(
                    item: item,
                    lookup: dictionaryService?.lookup(item.text),
                    cropImagePath: cropImagePath
                )
            }
            let captured = CapturedImage(
                sourceType: .photoLibrary,
                originalImagePath: capturedImagePath,
                ocrCompletedAt: Date(),
                ocrRawText: recognizedItems.map(\.text).joined(separator: "\n")
            )
            modelContext.insert(captured)

            for savedItem in savedItems {
                let item = savedItem.item
                let textItem = RecognizedTextItem(
                    text: item.text,
                    normalizedText: WordNormalizer.normalize(item.text),
                    boundingBox: item.boundingBox,
                    lineIndex: 0,
                    confidence: Double(item.confidence),
                    capturedImage: captured
                )
                let reviewState = ReviewState()
                let word = WordEntry(
                    word: item.text,
                    phonetic: savedItem.lookup?.phonetic ?? "",
                    chineseMeaning: savedItem.lookup?.chineseMeaning ?? "",
                    partOfSpeech: savedItem.lookup?.partOfSpeech ?? "",
                    sourceContext: item.text,
                    cropImagePath: savedItem.cropImagePath,
                    capturedImage: captured,
                    sourceTextItem: textItem,
                    reviewState: reviewState
                )

                modelContext.insert(textItem)
                modelContext.insert(reviewState)
                modelContext.insert(word)
            }

            try modelContext.save()
            saveMessage = "已保存 \(selectedItems.count) 个词"
            selectedIDs.removeAll()
        } catch {
            modelContext.rollback()
            errorMessage = "保存失败，请稍后重试。"
        }
    }
}

private struct SelectedWordSavePayload {
    let item: OCRResultItem
    let lookup: DictionaryLookupEntry?
    let cropImagePath: String?
}
