//
//  Classifier.swift
//  PhotoSorter
//  本地分类引擎：元数据 → OCR 关键词 → 视觉规则（v1 本地，不上传）
//

import Foundation
import Photos
import Vision
import CoreImage

struct Classified {
    let major: Major
    let subID: String
    let confidence: Double
    let text: String
}

enum Classifier {

    /// 对单张资源做分类。必须在后台队列调用。
    static func classify(asset: PHAsset, ocrText: String?) -> Classified {
        let isScreenshot = asset.mediaSubtypes.contains(.photoScreenshot)

        let text = (ocrText ?? "").lowercased()

        if isScreenshot {
            let sub = screenshotSubID(text: text)
            return Classified(major: .screenshot, subID: sub.id, confidence: sub.conf, text: text)
        }

        // 非截图：照片 / 下载图的精确区分受系统限制，v1 先归入照片，
        // 下载特征（表情包、网图、二维码）由 OCR/视觉规则补充。
        let sub = photoSubID(text: text)
        return Classified(major: .photo, subID: sub.id, confidence: sub.conf, text: text)
    }

    // MARK: - 截图细分

    private static func screenshotSubID(text: String) -> (id: String, conf: Double) {
        if containsAny(text, ["验证码", "短信", "登录码", "校验码"]) {
            return ("sc-code", 0.8)
        }
        if containsAny(text, ["饿了么", "蜂鸟"]) { return ("sc-eleme", 0.6) }
        if containsAny(text, ["美团", "骑手", "配送订单"]) { return ("sc-meituan", 0.6) }
        if containsAny(text, ["高德", "地图", "导航", "路线", "公里"]) { return ("sc-map", 0.8) }
        if containsAny(text, ["微信", "聊天", "朋友圈", "撤回"]) { return ("sc-wechat", 0.6) }
        return ("sc-wechat", 0.4)
    }

    // MARK: - 照片细分

    private static func photoSubID(text: String) -> (id: String, conf: Double) {
        if containsAny(text, ["门", "楼栋", "门牌", "前台", "交接", "送达", "已送达"]) {
            return ("ph-deliver", 0.55)
        }
        if containsAny(text, ["餐", "饭", "面", "奶茶", "饮料", "盒", "套餐"]) {
            return ("ph-meal", 0.5)
        }
        return ("ph-other", 0.4)
    }

    private static func containsAny(_ text: String, _ keys: [String]) -> Bool {
        keys.contains { text.contains($0) }
    }

    // MARK: - 本地 OCR

    /// 对图片做本地文字识别（Vision）。失败返回空字符串。
    static func recognizeText(ciImage: CIImage, completion: @escaping (String) -> Void) {
        let request = VNRecognizeTextRequest { req, _ in
            let observations = req.results as? [VNRecognizedTextObservation] ?? []
            let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
            DispatchQueue.main.async { completion(text) }
        }
        request.recognitionLanguages = ["zh-Hans", "en-US"]
        request.recognitionLevel = .fast
        let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
        do {
            try handler.perform([request])
        } catch {
            completion("")
        }
    }
}
