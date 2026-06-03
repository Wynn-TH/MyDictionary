import SwiftUI
import SwiftData
import UIKit

struct OCRSelectionView: View {
    let image: UIImage

    @Environment(\.modelContext) private var modelContext

    @State private var recognizedItems: [OCRResultItem] = []
    @State private var selectableWords: [OCRSelectableWord] = []
    @State private var selectedIDs: Set<UUID> = []
    @State private var isRecognizing = false
    @State private var isSaving = false
    @State private var hasRecognized = false
    @State private var errorMessage: String?
    @State private var saveMessage: String?
    @State private var wordListScrollOffset: CGFloat = 0

    private let imageStore = ImageFileStore()
    private let imageCropper = ImageCropper()
    private let lookupResolver = DictionaryLookupResolver(localDictionary: try? DictionaryService.bundled())
    private let expandedPreviewHeight: CGFloat = 330
    private let collapsedPreviewHeight: CGFloat = 140

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                imagePreview
                    .frame(height: previewHeight, alignment: .top)
                    .clipped()
                    .background(Color(.secondarySystemBackground))
                    .animation(.smooth(duration: 0.18), value: previewHeight)

                VStack(spacing: 10) {
                    if isRecognizing {
                        ProgressView("正在识别文字...")
                    }

                    if isSaving {
                        ProgressView("正在补全词典信息...")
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

                    wordSelectionList
                        .frame(maxHeight: .infinity)

                    Button {
                        Task {
                            await saveSelectedWords()
                        }
                    } label: {
                        Text("保存选中的 \(selectedIDs.count) 个词")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedIDs.isEmpty || isSaving)
                }
                .padding()
                .frame(
                    width: proxy.size.width,
                    height: max(0, proxy.size.height - previewHeight),
                    alignment: .top
                )
            }
        }
        .task {
            await recognize()
        }
    }

    private var previewHeight: CGFloat {
        OCRPreviewLayout.previewHeight(
            scrollOffset: wordListScrollOffset,
            expandedHeight: expandedPreviewHeight,
            collapsedHeight: collapsedPreviewHeight
        )
    }

    private var imagePreview: some View {
        GeometryReader { proxy in
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(width: proxy.size.width, height: expandedPreviewHeight, alignment: .top)
        }
        .accessibilityLabel("识别图片预览")
    }

    private var wordSelectionList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                GeometryReader { proxy in
                    Color.clear
                        .preference(
                            key: WordListScrollOffsetPreferenceKey.self,
                            value: -proxy.frame(in: .named("wordListScroll")).minY
                        )
                }
                .frame(height: 1)

                if !isRecognizing && selectableWords.isEmpty {
                    ContentUnavailableView(
                        "没有可选单词",
                        systemImage: "text.magnifyingglass",
                        description: Text("可以换一张更清晰的图片，或者返回后使用手动输入。")
                    )
                    .padding(.top, 24)
                }

                ForEach(selectableWords) { word in
                    Button {
                        toggleSelection(for: word.id)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: selectedIDs.contains(word.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selectedIDs.contains(word.id) ? .green : .secondary)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(word.text)
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                Text(word.sourceItem.text)
                                    .font(.caption)
                                    .lineLimit(1)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(Int(word.sourceItem.confidence * 100))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(selectedIDs.contains(word.id) ? Color.green.opacity(0.12) : Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .coordinateSpace(name: "wordListScroll")
        .onPreferenceChange(WordListScrollOffsetPreferenceKey.self) { offset in
            wordListScrollOffset = OCRPreviewLayout.clampedScrollOffset(
                offset,
                expandedHeight: expandedPreviewHeight,
                collapsedHeight: collapsedPreviewHeight
            )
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
            selectableWords = OCRTextTokenizer.selectableWords(from: recognizedItems)
        } catch {
            errorMessage = "文字识别失败，请换一张更清晰的图片。"
        }

        isRecognizing = false
    }

    private func saveSelectedWords() async {
        let selectedWords = selectableWords.filter { selectedIDs.contains($0.id) }
        guard !selectedWords.isEmpty else {
            return
        }

        isSaving = true
        defer {
            isSaving = false
        }

        errorMessage = nil
        saveMessage = nil

        do {
            let capturedImagePath = try imageStore.saveJPEG(image, folder: "originals")
            var savedItems: [SelectedWordSavePayload] = []

            for word in selectedWords {
                let item = word.sourceItem
                let cropImagePath: String?
                if let crop = imageCropper.crop(image: image, visionBox: item.boundingBox) {
                    cropImagePath = try imageStore.saveJPEG(crop, folder: "crops")
                } else {
                    cropImagePath = nil
                }

                let lookup = await lookupResolver.lookup(word.text)

                savedItems.append(SelectedWordSavePayload(
                    word: word,
                    lookup: lookup,
                    cropImagePath: cropImagePath
                ))
            }

            let captured = CapturedImage(
                sourceType: .photoLibrary,
                originalImagePath: capturedImagePath,
                ocrCompletedAt: Date(),
                ocrRawText: recognizedItems.map(\.text).joined(separator: "\n")
            )
            modelContext.insert(captured)

            for savedItem in savedItems {
                let wordCandidate = savedItem.word
                let item = wordCandidate.sourceItem
                let textItem = RecognizedTextItem(
                    text: wordCandidate.text,
                    normalizedText: WordNormalizer.normalize(wordCandidate.text),
                    boundingBox: item.boundingBox,
                    lineIndex: 0,
                    confidence: Double(item.confidence),
                    capturedImage: captured
                )
                let reviewState = ReviewState()
                let word = WordEntry(
                    word: wordCandidate.text,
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
            saveMessage = "已保存 \(selectedWords.count) 个词"
            selectedIDs.removeAll()
        } catch {
            modelContext.rollback()
            errorMessage = "保存失败，请稍后重试。"
        }
    }
}

private struct SelectedWordSavePayload {
    let word: OCRSelectableWord
    let lookup: DictionaryLookupEntry?
    let cropImagePath: String?
}

private struct WordListScrollOffsetPreferenceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

enum OCRPreviewLayout {
    static func previewHeight(
        scrollOffset: CGFloat,
        expandedHeight: CGFloat,
        collapsedHeight: CGFloat
    ) -> CGFloat {
        expandedHeight - clampedScrollOffset(
            scrollOffset,
            expandedHeight: expandedHeight,
            collapsedHeight: collapsedHeight
        )
    }

    static func clampedScrollOffset(
        _ offset: CGFloat,
        expandedHeight: CGFloat,
        collapsedHeight: CGFloat
    ) -> CGFloat {
        min(max(offset, 0), max(expandedHeight - collapsedHeight, 0))
    }
}
