//
//  SettingsView.swift
//  PhotoSorter
//  设置：回收站保留天数、分类定期删除、保护开关、隐私
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store

    private let recycleOptions: [(label: String, days: Int)] = [
        ("7天", 7), ("30天", 30), ("90天", 90), ("不自动", -1)
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("回收站保留天数") {
                    Picker("保留天数", selection: Binding(
                        get: { store.settings.recycleDays },
                        set: { store.setRecycleDays($0) })) {
                        ForEach(recycleOptions.indices, id: \.self) { i in
                            Text(recycleOptions[i].label).tag(recycleOptions[i].days)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("指定分类定期删除") {
                    ForEach(Catalog.categories) { cat in
                        HStack {
                            Label(cat.name, systemImage: cat.icon)
                            Spacer()
                            Picker("周期", selection: Binding(
                                get: { store.settings.categoryRules[cat.id] ?? cat.defaultRule },
                                set: { store.setRule(subID: cat.id, option: $0) })) {
                                ForEach(RuleOption.allCases, id: \.rawValue) { o in
                                    Text(o.rawValue).tag(o.rawValue)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                    }
                }

                Section("清理规则") {
                    Toggle("彻底删除前二次确认", isOn: Binding(
                        get: { store.settings.confirmBeforePurge },
                        set: { store.setConfirm($0) }))
                    Toggle("标记保留的图片不自动清理", isOn: Binding(
                        get: { store.settings.protectKept },
                        set: { store.setProtect($0) }))
                }

                Section("隐私说明") {
                    Text("所有识别在设备本地完成，照片不上传、不联网分析；本地仅保存分类索引，原图仍在系统相册。")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("设置")
        }
    }
}
