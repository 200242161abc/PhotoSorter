//
//  ThumbnailView.swift
//  PhotoSorter
//  相册缩略图加载
//

import SwiftUI
import Photos

struct ThumbnailView: View {
    let assetID: String
    @EnvironmentObject var library: PhotoLibrary
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.gray.opacity(0.15)
            }
        }
        .onAppear { load() }
    }

    private func load() {
        guard let asset = library.asset(by: assetID) else { return }
        library.thumbnail(for: asset, target: CGSize(width: 120, height: 120)) { img in
            image = img
        }
    }
}
