//
//  BinView.swift
//  PhotoSorter
//  回收站：恢复 / 彻底删除 / 清空
//

import SwiftUI

struct BinView: View {
    @EnvironmentObject var store: Store
    @State private var purgeTarget: PhotoRecord?
    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if store.binRecords.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "trash")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            Text("回收站是空的").font(.headline)
                            Text("移入回收站的图片可在这里恢复")
                                .font(.footnote).foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(store.binRecords) { rec in
                            row(rec)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("回收站")
            .toolbar {
                if !store.binRecords.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("清空") { showClearConfirm = true }
                            .foregroundColor(.red)
                    }
                }
            }
            .confirmationDialog("彻底删除这条？", isPresented: Binding(
                get: { purgeTarget != nil }, set: { if !$0 { purgeTarget = nil } })) {
                Button("彻底删除", role: .destructive) {
                    if let t = purgeTarget { store.purge(t) }
                    purgeTarget = nil
                }
                Button("取消", role: .cancel) {}
            }
            .confirmationDialog("清空回收站？此操作不可恢复", isPresented: $showClearConfirm) {
                Button("清空回收站", role: .destructive) { store.clearBin() }
                Button("取消", role: .cancel) {}
            }
        }
    }

    private func row(_ rec: PhotoRecord) -> some View {
        HStack(spacing: 12) {
            ThumbnailView(assetID: rec.assetID)
                .frame(width: 58, height: 58)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(rec.title).font(.subheadline.weight(.medium))
                Text("原分类：\(Catalog.category(by: rec.subID)?.name ?? "其他")")
                    .font(.caption2).foregroundColor(.secondary)
                if let exp = rec.expireAt {
                    Text("到期：\(exp.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption2).foregroundColor(.orange)
                }
            }
            Spacer()

            Button("恢复") { store.restore(rec) }
                .buttonStyle(.bordered)
            Button(role: .destructive) {
                if store.settings.confirmBeforePurge { purgeTarget = rec } else { store.purge(rec) }
            } label: {
                Image(systemName: "trash")
            }
        }
        .padding(.vertical, 4)
    }
}
