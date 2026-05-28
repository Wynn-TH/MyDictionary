import SwiftUI
import UIKit

struct OCRSelectionView: View {
    let image: UIImage

    @State private var recognizedItems: [OCRResultItem] = []
    @State private var selectedIDs: Set<UUID> = []
    @State private var isRecognizing = false
    @State private var hasRecognized = false
    @State private var errorMessage: String?

    private let ocrService = OCRService()
    private let coordinateMapper = OCRCoordinateMapper()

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

        do {
            recognizedItems = try await ocrService.recognizeText(in: image)
        } catch {
            errorMessage = "文字识别失败，请换一张更清晰的图片。"
        }

        isRecognizing = false
    }

    private func saveSelectedWords() {
        // Task 9: persist selected OCR words with the captured image.
    }
}
