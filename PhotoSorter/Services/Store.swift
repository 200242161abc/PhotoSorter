//
//  Store.swift
//  PhotoSorter
//  本地索引持久化（UserDefaults + Codable），不保存原图
//

import Foundation
import SwiftUI

final class Store: ObservableObject {

    @Published var records: [PhotoRecord] = []
    @Published var settings: CleanupSettings = .default

    private let recordsKey = "ps.records.v1"
    private let settingsKey = "ps.settings.v1"

    init() {
        load()
        // 用目录默认规则补齐未配置的分类周期
        for cat in Catalog.categories where settings.categoryRules[cat.id] == nil {
            settings.categoryRules[cat.id] = cat.defaultRule
        }
    }

    // MARK: - 持久化

    func load() {
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([PhotoRecord].self, from: data) {
            records = decoded
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(CleanupSettings.self, from: data) {
            settings = decoded
        }
    }

    private func saveRecords() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: recordsKey)
        }
    }

    private func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }

    // MARK: - 记录操作

    func record(for assetID: String) -> PhotoRecord? {
        records.first { $0.assetID == assetID }
    }

    func upsert(_ record: PhotoRecord) {
        if let idx = records.firstIndex(where: { $0.assetID == record.assetID }) {
            records[idx] = record
        } else {
            records.append(record)
        }
        saveRecords()
    }

    func update(_ assetID: String, mutate: (inout PhotoRecord) -> Void) {
        guard let idx = records.firstIndex(where: { $0.assetID == assetID }) else { return }
        mutate(&records[idx])
        saveRecords()
    }

    // MARK: - 回收站

    func trash(_ record: PhotoRecord) {
        update(record.assetID) { r in
            r.trashed = true
            r.trashedAt = Date()
            r.expireAt = Self.expireDate(basedOn: Date(), settings: settings)
        }
    }

    func restore(_ record: PhotoRecord) {
        update(record.assetID) { r in
            r.trashed = false
            r.trashedAt = nil
            r.expireAt = nil
        }
    }

    func purge(_ record: PhotoRecord) {
        records.removeAll { $0.assetID == record.assetID }
        saveRecords()
    }

    func clearBin() {
        records.removeAll { $0.trashed }
        saveRecords()
    }

    // MARK: - 周期计算

    static func expireDate(basedOn date: Date, settings: CleanupSettings) -> Date? {
        guard settings.recycleDays > 0 else { return nil }
        return Calendar.current.date(byAdding: .day, value: settings.recycleDays, to: date)
    }

    /// 清理到期项：返回被彻底删除的数量
    @discardableResult
    func cleanupExpired() -> Int {
        let now = Date()
        var purged = 0
        records = records.filter { r in
            let protected = settings.protectKept && r.protected
            guard r.trashed, !protected else { return true }
            if let exp = r.expireAt, exp <= now {
                purged += 1
                return false
            }
            return true
        }
        if purged > 0 { saveRecords() }
        return purged
    }

    // MARK: - 统计

    func records(in major: Major) -> [PhotoRecord] {
        records.filter { $0.major == major && !$0.trashed }
    }

    func records(subID: String) -> [PhotoRecord] {
        records.filter { $0.subID == subID && !$0.trashed }
    }

    var binRecords: [PhotoRecord] {
        records.filter { $0.trashed }
            .sorted { ($0.trashedAt ?? .distantPast) > ($1.trashedAt ?? .distantPast) }
    }

    func count(in major: Major) -> Int { records(in: major).count }

    // MARK: - 设置

    func setRule(subID: String, option: String) {
        settings.categoryRules[subID] = option
        saveSettings()
    }

    func setRecycleDays(_ days: Int) {
        settings.recycleDays = days
        saveSettings()
    }

    func setConfirm(_ on: Bool) { settings.confirmBeforePurge = on; saveSettings() }
    func setProtect(_ on: Bool) { settings.protectKept = on; saveSettings() }
}
