import UIKit

enum ImageFileStoreError: Error {
    case jpegEncodingFailed
}

struct ImageFileStore {
    private let rootDirectory: URL
    private let fileManager: FileManager

    init(
        rootDirectory: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Images"),
        fileManager: FileManager = .default
    ) {
        self.rootDirectory = rootDirectory
        self.fileManager = fileManager
    }

    func saveJPEG(_ image: UIImage, folder: String, quality: CGFloat = 0.85) throws -> String {
        let folderURL = rootDirectory.appendingPathComponent(folder, isDirectory: true)
        try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: true)

        guard let data = image.jpegData(compressionQuality: quality) else {
            throw ImageFileStoreError.jpegEncodingFailed
        }

        let fileURL = folderURL.appendingPathComponent(UUID().uuidString).appendingPathExtension("jpg")
        try data.write(to: fileURL, options: .atomic)
        return fileURL.path
    }

    func loadImage(at path: String) -> UIImage? {
        UIImage(contentsOfFile: path)
    }
}
