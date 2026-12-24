//
//  HomeView.swift
//  PhotoSorter
//  首页：一级大类 → 二级细分
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var library: PhotoLibrary

    private let majors = Major.allCases

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    statsRow
                    ForEach(majors, id: \.self) { major in
                        majorCard(major)
                    }
                }
                .padding(16)
            }
            .background(backgroundGradient)
            .navigationTitle("照片整理")
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("照片整理").font(.largeTitle.bold())
                Text("上次扫描：今天 · 共 \(library.assets.count) 张")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            statBox(title: "\(store.records.count)", label: "已索引")
            statBox(title: "\(store.binRecords.count)", label: "回收站")
            statBox(title: "\(pendingCount)", label: "待确认")
        }
    }

    private var pendingCount: Int {
        store.records.filter { $0.confidence < 0.5 && !$0.trashed }.count
    }

    private func statBox(title: String, label: String) -> some View {
        VStack {
            Text(title).font(.title2.bold())
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassCard()
    }

    private func majorCard(_ major: Major) -> some View {
        let subs = Catalog.subs(of: major)
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(destination: DetailView(subID: subs.first?.id ?? Catalog.fallback.id)) {
                HStack(spacing: 13) {
                    Image(systemName: majorIcon(major))
                        .font(.title2)
                        .frame(width: 46, height: 46)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    VStack(alignment: .leading) {
                        Text(major.title).font(.headline)
                        Text(majorDesc(major)).font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("\(store.count(in: major)) 张").font(.subheadline.bold())
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            Divider().padding(.leading, 16)

            ForEach(subs) { cat in
                NavigationLink(destination: DetailView(subID: cat.id)) {
                    HStack(spacing: 10) {
                        Image(systemName: cat.icon)
                            .frame(width: 32, height: 32)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 11))
                        VStack(alignment: .leading) {
                            Text(cat.name).font(.subheadline.weight(.medium))
                            Text(confidenceLabel(cat.id)).font(.caption2).foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("\(store.records(subID: cat.id).count)").font(.caption).foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                NavigationLink(destination: DetailView(subID: subs.first?.id ?? Catalog.fallback.id)) {
                    Text("浏览细分").frame(maxWidth: .infinity).padding(.vertical, 9)
                }
                .buttonStyle(.plain)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 13))

                Button(role: .destructive) {
                    trashMajor(major)
                } label: {
                    Text("本类一键删除").frame(maxWidth: .infinity).padding(.vertical, 9)
                }
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .padding(16)
        }
        .glassCard()
    }

    private func majorIcon(_ major: Major) -> String {
        switch major {
        case .screenshot: return "rectangle.on.rectangle"
        case .download:   return "arrow.down.to.line"
        case .photo:      return "photo"
        }
    }

    private func majorDesc(_ major: Major) -> String {
        switch major {
        case .screenshot: return "系统截图、界面单据等"
        case .download:   return "保存的图片、表情包、网图等"
        case .photo:      return "相机拍摄的照片"
        }
    }

    private func confidenceLabel(_ subID: String) -> String {
        let recs = store.records(subID: subID)
        guard let avg = recs.map(\.confidence).average() else { return "待确认" }
        return avg >= 0.7 ? "高置信" : (avg >= 0.5 ? "中置信" : "待确认")
    }

    private func trashMajor(_ major: Major) {
        store.records(in: major).forEach { store.trash($0) }
    }

    private var backgroundGradient: some View {
        LinearGradient(colors: [Color(hex: "#dbe6f5"), Color(hex: "#eef1f8"), Color(hex: "#e6ecf7")],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }
}

extension Array where Element == Double {
    func average() -> Double? { isEmpty ? nil : reduce(0, +) / Double(count) }
}

extension Color {
    init(hex: String) {
        let v = Int(hex.dropFirst(), radix: 16) ?? 0
        self.init(red: Double((v >> 16) & 255) / 255,
                  green: Double((v >> 8) & 255) / 255,
                  blue: Double(v & 255) / 255)
    }
}
