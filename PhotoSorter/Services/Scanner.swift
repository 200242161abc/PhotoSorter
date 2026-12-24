//
//  Scanner.swift
//  PhotoSorter
//  后台扫描：把未索引的照片分类写入本地索引
//

import Foundation
import Photos
import UIKit
import CoreImage

final class Scanner {
    static let shared = Scanner()

    func sync(store: Store, library: PhotoLibrary) {
        let pending = library.assets.filter { store.record(for: $0.localIdentifier) == nil }
        guard !pending.isEmpty else { return }

        DispatchQueue.global(qos: .utility).async {
            for asset in pending {
                let classified = Classifier.classify(asset: asset, ocrText: nil)
                let record = PhotoRecord(
                    assetID: asset.localIdentifier,
                    major: classified.major,
                    subID: classified.subID,
                    title: title(for: asset),
                    date: asset.creationDate ?? Date(),
                    confidence: classified.confidence,
                    note: "",
                    protected: false,
                    trashed: false,
                    trashedAt: nil,
                    expireAt: nil
                )
                DispatchQueue.main.async {
                    store.upsert(record)
                }
            }
        }
    }

    private func title(for asset: PHAsset) -> String {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd HH:mm"
        return "照片 \(df.string(from: asset.creationDate ?? Date()))"
    }
}
