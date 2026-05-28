import PhotosUI
import SwiftUI
import UIKit

struct CaptureView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isShowingCamera = false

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
                }
            }
            .task(id: selectedItem) {
                guard let selectedItem else {
                    return
                }

                guard let data = try? await selectedItem.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else {
                    return
                }

                selectedImage = image
            }
        }
    }
}

#Preview {
    CaptureView()
}
