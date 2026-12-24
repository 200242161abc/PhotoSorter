//
//  Catalog.swift
//  PhotoSorter
//  两级分类目录定义（与原型一致）
//

import Foundation

enum Catalog {

    static let categories: [Category] = [
        // 截图
        Category(id: "sc-wechat",  major: .screenshot, name: "微信截图",   icon: "bubble.left.and.bubble.right", defaultRule: "30 天"),
        Category(id: "sc-meituan", major: .screenshot, name: "美团截图",   icon: "doc.text",                 defaultRule: "7 天"),
        Category(id: "sc-eleme",   major: .screenshot, name: "饿了么截图", icon: "doc.text",                 defaultRule: "7 天"),
        Category(id: "sc-map",     major: .screenshot, name: "地图截图",   icon: "map",                     defaultRule: "30 天"),
        Category(id: "sc-code",    major: .screenshot, name: "验证码/短信", icon: "number",                  defaultRule: "7 天"),

        // 下载图
        Category(id: "dl-meme",  major: .download, name: "表情包/贴图", icon: "sticker",   defaultRule: "30 天"),
        Category(id: "dl-web",    major: .download, name: "网图/素材",  icon: "globe",    defaultRule: "30 天"),
        Category(id: "dl-qr",     major: .download, name: "二维码/卡片", icon: "qrcode",   defaultRule: "30 天"),

        // 照片
        Category(id: "ph-deliver", major: .photo, name: "送达照片", icon: "box",       defaultRule: "7 天"),
        Category(id: "ph-meal",   major: .photo, name: "餐品照片", icon: "fork.knife", defaultRule: "30 天"),
        Category(id: "ph-other",   major: .photo, name: "其他拍摄", icon: "photo",     defaultRule: "不自动"),
    ]

    static func category(by id: String) -> Category? {
        categories.first { $0.id == id }
    }

    static func subs(of major: Major) -> [Category] {
        categories.filter { $0.major == major }
    }

    /// 兜底分类：未命中规则时使用
    static let fallback = Category(id: "ph-other", major: .photo, name: "其他拍摄", icon: "photo", defaultRule: "不自动")
}
