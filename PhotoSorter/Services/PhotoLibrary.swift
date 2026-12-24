//
//  PhotoLibrary.swift
//  PhotoSorter
//  PhotoKit 授权与相册读取
//

import Foundation
import Photos
import UIKit

final class PhotoLibrary: ObservableObject {

    @Published var authorized = false
    @Published var assets: [PHAsset] = []

    static let shared = PhotoLibrary()

    private let manager = PHImageManager.default()

    func requestAuthorization() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            authorized = true
            fetch()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
                DispatchQueue.main.async {
                    self?.authorized = (status == .authorized || status == .limited)
                    if self?.authorized == true { self?.fetch() }
                }
            }
        default:
            authorized = false
        }
    }

    func fetch() {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: .image, options: options)
        assets = result.objects(at: IndexSet(0..<result.count))
    }

    /// 取缩略图
    func thumbnail(for asset: PHAsset, target: CGSize, completion: @escaping (UIImage?) -> Void) {
        let request = PHImageRequestOptions()
        request.deliveryMode = .opportunistic
        request.resizeMode = .fast
        manager.requestImage(for: asset, targetSize: target, contentMode: .aspectFill, options: request) { image, _ in
            completion(image)
        }
    }

    func asset(by id: String) -> PHAsset? {
        assets.first { $0.localIdentifier == id }
    }
}
