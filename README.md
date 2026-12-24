# 照片整理 PhotoSorter（iOS / SwiftUI）

面向骑手场景的本地相册智能分类整理 App：先把整体相册粗分为 **截图 / 下载图 / 照片** 三大类，再在大类内细分来源；拍摄类（送达照片、餐品照片）可点进去单张编辑或一键全选删除；内置软删除回收站、按分类定期删除、回收站保留天数自动清理；UI 为苹果透明玻璃材质 + 简洁线性图标。

## 功能清单

- **两级分类**
  - 一级：截图、下载图、照片
  - 二级：微信/美团/饿了么/地图/验证码截图、表情包/网图/二维码、送达照片/餐品照片/其他拍摄
- **浏览与删除**
  - 大类卡片可一键移入回收站
  - 进入细分分类可勾选多选、单张编辑备注、标记保留、单张删除
  - 细分分类支持「一键全选删除」
- **回收站**
  - 恢复、彻底删除、清空回收站
  - 到期自动清理；标记保留的图片受保护
- **定期清理**
  - 设置页可单独配置回收站保留天数（7 / 30 / 90 天 / 不自动）
  - 可给每个细分分类单独设定定期删除周期（不自动 / 7 / 30 / 90 天）
  - 彻底删除前二次确认开关
- **隐私**：识别在设备本地完成，照片不上传、不联网；本地只存分类索引，原图仍在系统相册。

## 目录结构

```
PhotoSorter/
├─ project.yml                      # XcodeGen 工程配置（bundle ID、权限、部署版本）
├─ .github/workflows/build-ipa.yml   # GitHub Actions 云端打包流程
└─ PhotoSorter/
   ├─ PhotoSorterApp.swift          # App 入口
   ├─ Models/                       # 数据模型、分类目录
   ├─ Services/                     # 本地存储、PhotoKit、分类引擎、扫描器
   └─ Views/                        # 首页、详情、回收站、设置、缩略图
```

## 重要说明：为什么 Windows 上不能直接出 IPA

iOS 工程必须在 **macOS + Xcode** 下编译、归档、签名。本机是 Windows，没有 swift / xcodebuild / codesign，因此本工程走 **GitHub Actions 云端 macOS runner** 打包：在云端 Mac 完成归档并打包成未签名 IPA，再回到 Windows 用 Sideloadly（或 AltStore 等）侧签安装。

## 一、推送到 GitHub

1. 在 GitHub 新建一个私有仓库（例如 `PhotoSorter`）。
2. 把本 `PhotoSorter` 文件夹里的全部内容上传到仓库根目录：
   - 命令行方式：
     ```bash
     git init
     git add .
     git commit -m "PhotoSorter"
     git branch -M main
     git remote add origin <你的仓库地址>
     git push -u origin main
     ```
   - 或用 GitHub Desktop / 网页拖拽上传，保持 `project.yml`、`.github/workflows/`、`PhotoSorter/` 的相对位置不变。

## 二、云端构建 IPA

1. 推送后进入仓库的 **Actions** 标签页，找到 **Build IPA** 工作流。
2. 若未自动触发，点 **Run workflow** 手动运行。
3. 等待作业完成（约几分钟），进入本次运行的摘要页，在 **Artifacts** 下载 `PhotoSorter-unsigned-ipa`，解压得到 `PhotoSorter.ipa`。

> 产物是**未签名** IPA，需要用自己的 Apple ID 侧签后才能安装。

## 三、Windows 侧签安装

1. 安装 [Sideloadly](https://sideloadly.io/)（或 AltStore），数据线连接 iPhone，开启信任。
2. Sideloadly 中选择 `PhotoSorter.ipa`，填入 Apple ID（免费账号即可，签名 7 天有效）。
3. 点击 Start 完成侧签安装；手机「设置 → 通用 → VPN 与设备管理」中信任该开发者证书。
4. 首次打开相册整理 App 时，允许相册访问权限，App 会在后台扫描并分类。

## 可调整项

- **Bundle ID**：改 `project.yml` 里的 `PRODUCT_BUNDLE_IDENTIFIER`（当前占位 `com.photosorter.app`）。
- **部署版本**：`project.yml` 里的 `IPHONEOS_DEPLOYMENT_TARGET`（当前 16.0）。
- **分类规则 / 关键词**：`PhotoSorter/Services/Classifier.swift`。
- **分类目录与默认周期**：`PhotoSorter/Models/Catalog.swift`。

## 已知限制与后续迭代（v1）

- 本工程在 Windows 侧手写，**未经过本地编译验证**；首次云端构建如出现小报错，按 Actions 日志微调即可。
- 截图「来源 App」系统不提供字段，当前靠本地 OCR 关键词推断并带置信度，可手动纠正；后续可接入本地视觉模型积累样本库。
- 食物 / 送达场景的视觉识别当前为关键词规则，预留了 Vision/CoreML 扩展位，后续可替换为本地图像分类模型。
- 彻底删除最终仍调用 PhotoKit 从系统相册移除；v1 回收站先做索引层软删除，后续补齐真正的 PhotoKit 删除调用。
