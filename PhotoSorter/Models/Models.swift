//
//  Models.swift
//  PhotoSorter
//  数据模型：两级分类、照片记录、清理规则
//

import Foundation

/// 一级大类
enum Major: String, Codable, CaseIterable, Identifiable {
    case screenshot   // 截图
    case download     // 下载图
    case photo        // 照片

    var id: String { rawValue }

    var title: String {
        switch self {
        case .screenshot: return "截图"
        case .download:   return "下载图"
        case .photo:     return "照片"
        }
    }
}

/// 二级细分来源
struct Category: Identifiable, Codable, Hashable {
    let id: String          // 细分 id，如 sc-wechat
    let major: Major
    let name: String
    let icon: String       // 图标键，对应 SF Symbol 名称
    let defaultRule: String // 默认定期删除周期：不自动 / 7 天 / 30 天 / 90 天
}

/// 单张照片在 App 内的索引记录（原图仍在系统相册，这里只存索引）
struct PhotoRecord: Identifiable, Codable, Hashable {
    let assetID: String          // PHAsset.localIdentifier
    var major: Major
    var subID: String
    var title: String
    var date: Date
    var confidence: Double       // 0...1
    var note: String
    var protected: Bool          // 标记保留，不参与自动清理
    var trashed: Bool
    var trashedAt: Date?
    var expireAt: Date?          // 回收站彻底删除时间

    var id: String { assetID }
}

/// 清理规则（设置页）
struct CleanupSettings: Codable, Hashable {
    /// 回收站保留天数：-1 表示不自动
    var recycleDays: Int
    /// 各细分分类定期删除周期：subID -> "不自动" / "7 天" / "30 天" / "90 天"
    var categoryRules: [String: String]
    var confirmBeforePurge: Bool
    var protectKept: Bool

    static let `default` = CleanupSettings(
        recycleDays: 30,
        categoryRules: [:],
        confirmBeforePurge: true,
        protectKept: true
    )
}

/// 周期选项
enum RuleOption: String, CaseIterable {
    case off    = "不自动"
    case d7     = "7 天"
    case d30    = "30 天"
    case d90    = "90 天"

    var days: Int? {
        switch self {
        case .off: return nil
        case .d7:  return 7
        case .d30: return 30
        case .d90: return 90
        }
    }
}
