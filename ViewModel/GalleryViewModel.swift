import Foundation
import Photos
import SwiftUI
import Combine

class GalleryViewModel: ObservableObject {
    @Published var images: [ImageModel] = []
    @Published var isGalleryAccessDenied = false
    @Published var currentIndex: Int = 0
    @Published var imagesToDelete: [PHAsset] = []
    @Published var isLoading: Bool = true
    @Published var isGalleryEmpty: Bool = false

    private var flaggedImages: [String: Date] {
        get {
            if let data = UserDefaults.standard.data(forKey: "flaggedImages"),
               let decoded = try? JSONDecoder().decode([String: Date].self, from: data) {
                return decoded
            }
            return [:]
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(encoded, forKey: "flaggedImages")
            }
        }
    }

    @Published var deletionThreshold: Int = UserDefaults.standard.integer(forKey: "deletionThreshold")

    private var cancellables = Set<AnyCancellable>()

    init() {
        // Observe changes to deletionThreshold in UserDefaults
        UserDefaults.standard.publisher(for: \ .deletionThreshold)
            .sink { [weak self] newValue in
                self?.deletionThreshold = newValue
            }
            .store(in: &cancellables)
    }

    func requestGalleryAccess() {
        PHPhotoLibrary.requestAuthorization { status in
            switch status {
            case .authorized:
                self.loadImagesFromGallery()
            case .denied, .restricted:
                DispatchQueue.main.async {
                    self.isGalleryAccessDenied = true
                    self.isLoading = false
                }
            default:
                break
            }
        }
    }

    func loadImagesFromGallery() {
        DispatchQueue.global(qos: .userInitiated).async {
            let fetchOptions = PHFetchOptions()
            fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)

            var loadedImages: [ImageModel] = []

            fetchResult.enumerateObjects { asset, _, _ in
                let imageManager = PHImageManager.default()
                let targetSize = CGSize(width: 200, height: 200)
                let options = PHImageRequestOptions()
                options.isSynchronous = true

                imageManager.requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options) { image, _ in
                    if let image = image, self.shouldIncludeImage(asset: asset) {
                        loadedImages.append(ImageModel(image: image, asset: asset))
                    }
                }
            }

            DispatchQueue.main.async {
                self.images = loadedImages.shuffled() // Shuffle the images
                self.isLoading = false
                self.isGalleryEmpty = loadedImages.isEmpty

                // Debugging logs
                print("Loaded images count: \(loadedImages.count)")
                print("Flagged images: \(self.flaggedImages)")
                print("isGalleryEmpty: \(self.isGalleryEmpty)")
                print("isLoading: \(self.isLoading)")
            }
        }
    }

    private func shouldIncludeImage(asset: PHAsset) -> Bool {
        guard let localIdentifier = asset.localIdentifier.split(separator: "/").first else { return true }
        if let flagDate = flaggedImages[String(localIdentifier)] {
            return Date() > flagDate
        }
        return true
    }

    func deleteImage() {
        guard !images.isEmpty, currentIndex < images.count else { return }

        let assetToDelete = images[currentIndex].asset
        imagesToDelete.append(assetToDelete)

        DispatchQueue.main.async {
            self.images.remove(at: self.currentIndex)

            if self.currentIndex >= self.images.count {
                self.currentIndex = max(0, self.images.count - 1)
            }

            self.isGalleryEmpty = self.images.isEmpty
        }

        if imagesToDelete.count >= deletionThreshold {
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.deleteAssets(self.imagesToDelete as NSArray)
            }) { success, error in
                if success {
                    DispatchQueue.main.async {
                        self.imagesToDelete.removeAll()
                    }
                } else if let error = error {
                    print("Error deleting images: \(error.localizedDescription)")
                }
            }
        }
    }

    func keepImage() {
        guard currentIndex < images.count else { return }

        let assetToKeep = images[currentIndex].asset
        if let localIdentifier = assetToKeep.localIdentifier.split(separator: "/").first {
            flaggedImages[String(localIdentifier)] = Calendar.current.startOfDay(for: Date()).addingTimeInterval(86400) // Until midnight
        }

        DispatchQueue.main.async {
            self.images.remove(at: self.currentIndex)

            if self.currentIndex >= self.images.count {
                self.currentIndex = max(0, self.images.count - 1)
            }

            self.isGalleryEmpty = self.images.isEmpty
        }
    }
}

extension UserDefaults {
    @objc dynamic var deletionThreshold: Int {
        get { integer(forKey: "deletionThreshold") }
        set { set(newValue, forKey: "deletionThreshold") }
    }
}
