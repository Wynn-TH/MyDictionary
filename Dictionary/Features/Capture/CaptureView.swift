import PhotosUI
import SwiftUI
import UIKit

struct CaptureView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isShowingCamera = false
    @State private var importErrorMessage: String?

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

#Preview {
    CaptureView()
}
