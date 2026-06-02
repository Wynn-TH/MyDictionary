import PhotosUI
import SwiftUI
import SwiftData
import UIKit

struct CaptureView: View {
    var onManualEntrySaved: () -> Void = {}

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isShowingCamera = false
    @State private var isShowingManualEntry = false
    @State private var importErrorMessage: String?

    private let lookupResolver = DictionaryLookupResolver(localDictionary: try? DictionaryService.bundled())

    var body: some View {
        NavigationStack {
            Group {
                if let selectedImage {
                    OCRSelectionView(image: selectedImage)
                } else {
                    VStack(spacing: 16) {
                        ContentUnavailableView(
                            "导入一张图片",
                            systemImage: "photo.badge.plus",
                            description: Text("从书本、截图、菜单或网页图片中选择英文单词。")
                        )

                        VStack(spacing: 12) {
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Label("从相册选择", systemImage: "photo.on.rectangle")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                isShowingCamera = true
                            } label: {
                                Label("拍照", systemImage: "camera")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                            Button {
                                isShowingManualEntry = true
                            } label: {
                                Label("手动输入", systemImage: "keyboard")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)

                            if let importErrorMessage {
                                Text(importErrorMessage)
                                    .font(.footnote)
                                    .foregroundStyle(.red)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("捕捉")
            .toolbar {
                if selectedImage != nil {
                    Button("重新选择") {
                        selectedImage = nil
                        selectedItem = nil
                    }
                }
            }
            .sheet(isPresented: $isShowingCamera) {
                CameraPicker { image in
                    selectedImage = image
                    selectedItem = nil
                    importErrorMessage = nil
                }
            }
            .sheet(isPresented: $isShowingManualEntry) {
                ManualWordEntryView(
                    lookupResolver: lookupResolver,
                    onSaved: onManualEntrySaved
                )
            }
            .task(id: selectedItem) {
                guard let selectedItem else {
                    return
                }

                importErrorMessage = nil

                do {
                    guard let data = try await selectedItem.loadTransferable(type: Data.self) else {
                        importErrorMessage = "无法读取这张图片，请重新选择。"
                        return
                    }

                    guard let image = UIImage(data: data) else {
                        importErrorMessage = "这张图片无法识别，请重新选择。"
                        return
                    }

                    selectedImage = image
                } catch {
                    importErrorMessage = "图片导入失败，请重新选择。"
                    return
                }
            }
        }
    }
}

private struct ManualWordEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let lookupResolver: DictionaryLookupResolver
    let onSaved: () -> Void

    @State private var inputText = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var saveMessage: String?

    private var parsedWords: [String] {
        WordInputParser.extractWords(from: inputText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("单词") {
                    TextEditor(text: $inputText)
                        .frame(minHeight: 140)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .disabled(isSaving)

                    if !parsedWords.isEmpty {
                        Text("将保存：\(parsedWords.joined(separator: ", "))")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                if let saveMessage {
                    Section {
                        Text(saveMessage)
                            .foregroundStyle(.green)
                    }
                }

                if isSaving {
                    Section {
                        ProgressView("正在补全词典信息...")
                    }
                }
            }
            .navigationTitle("手动输入")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        Task {
                            await saveWords()
                        }
                    }
                    .disabled(parsedWords.isEmpty || isSaving)
                }
            }
        }
    }

    private func saveWords() async {
        let words = parsedWords
        guard !words.isEmpty else {
            return
        }

        isSaving = true
        defer {
            isSaving = false
        }

        errorMessage = nil
        saveMessage = nil

        do {
            for wordText in words {
                let lookup = await lookupResolver.lookup(wordText)
                let reviewState = ReviewState()
                let word = WordEntry(
                    word: wordText,
                    phonetic: lookup?.phonetic ?? "",
                    chineseMeaning: lookup?.chineseMeaning ?? "",
                    partOfSpeech: lookup?.partOfSpeech ?? "",
                    sourceContext: "手动输入",
                    reviewState: reviewState
                )

                modelContext.insert(reviewState)
                modelContext.insert(word)
            }

            try modelContext.save()
            inputText = ""
            dismiss()
            onSaved()
        } catch {
            modelContext.rollback()
            errorMessage = "保存失败，请稍后重试。"
        }
    }
}

#Preview {
    CaptureView()
}
