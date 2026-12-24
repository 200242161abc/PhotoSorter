//
//  DetailView.swift
//  PhotoSorter
//  分类详情：浏览、多选、单张编辑/删除、一键全选删除
//

import SwiftUI

struct DetailView: View {
    @EnvironmentObject var store: Store
    let subID: String

    @State private var selected = Set<String>()
    @State private var editingRecord: PhotoRecord?
    @State private var noteText: String = ""

    private var category: Category { Catalog.category(by: subID) ?? Catalog.fallback }
    private var records: [PhotoRecord] { store.records(subID: subID) }

    var body: some View {
        List {
            Section {
                ForEach(records) { rec in
                    row(rec)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(selected.isEmpty ? "全选" : "取消全选") {
                    if selected.isEmpty {
                        selected = Set(records.map(\.assetID))
                    } else {
                        selected.removeAll()
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .sheet(item: $editingRecord) { rec in
            NavigationStack {
                Form {
                    TextField("备注", text: $noteText)
                }
                .navigationTitle("编辑备注")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { editingRecord = nil }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("保存") {
                            store.update(rec.assetID) { $0.note = noteText }
                            editingRecord = nil
                        }
                    }
                }
            }
        }
    }

    private func row(_ rec: PhotoRecord) -> some View {
        HStack(spacing: 12) {
            Button {
                toggle(rec.assetID)
            } label: {
                Image(systemName: selected.contains(rec.assetID) ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(selected.contains(rec.assetID) ? .blue : .secondary)
            }

            ThumbnailView(assetID: rec.assetID)
                .frame(width: 62, height: 62)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(rec.title).font(.subheadline.weight(.medium))
                Text(rec.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2).foregroundColor(.secondary)
                if !rec.note.isEmpty {
                    Text(rec.note).font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()

            Menu {
                Button("编辑备注") {
                    noteText = rec.note
                    editingRecord = rec
                }
                Button("标记保留") {
                    store.update(rec.assetID) { $0.protected = true }
                }
                Button(role: .destructive) {
                    store.trash(rec)
                } label: { Label("删除", systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
        .padding(.vertical, 4)
    }

    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button {
                store.records(subID: subID).forEach { store.trash($0) }
                selected.removeAll()
            } label: {
                Label("一键全选删除", systemImage: "trash")
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)

            Button {
                selected.forEach { id in
                    guard let rec = store.record(for: id) else { return }
                    store.trash(rec)
                }
                selected.removeAll()
            } label: {
                Label("移入回收站", systemImage: "trash")
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
            }
            .buttonStyle(.bordered)
            .disabled(selected.isEmpty)
        }
        .padding(16)
        .background(.ultraThinMaterial)
    }

    private func toggle(_ id: String) {
        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
    }
}
