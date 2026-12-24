//
//  PhotoSorterApp.swift
//  PhotoSorter
//  App 入口
//

import SwiftUI

@main
struct PhotoSorterApp: App {
    @StateObject private var store = Store()
    @StateObject private var library = PhotoLibrary.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(library)
                .onAppear {
                    library.requestAuthorization()
                    store.cleanupExpired()
                    Scanner.shared.sync(store: store, library: library)
                }
                .onChange(of: library.assets.count) { _ in
                    Scanner.shared.sync(store: store, library: library)
                }
        }
    }
}
