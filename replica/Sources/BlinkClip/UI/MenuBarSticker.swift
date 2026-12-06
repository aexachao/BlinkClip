import AppKit
import Combine
import Foundation
import os

/// 菜单栏贴纸：把包内 GIF 逐帧画回 `NSStatusBarButton.image`。
///
/// - 素材来自包内 `MenuBarStickers/*.gif`（`build-app.sh` 的资源白名单分发）；
/// - 偏好是应用级 UserDefaults（与网速开关同一层），不进剪贴板 store：
///   `blinkclip.menuBarSticker.name` 存素材文件名（不带扩展名），空值 = 原生模板小标；
/// - AppKit 不会自动播放 `button.image` 里的 GIF，所以这里用 ImageIO 解帧
///   （`CGImageSource` + `kCGImagePropertyGIFDelayTime`），每帧一个不重复的
///   `Timer` 按素材自身延迟推进；帧延迟缺失按 0.1s 兜底、过小值钳到 0.02s；
/// - 彩色帧**不是**模板图：浅深菜单栏都不重着色，靠素材自身轮廓可读，高亮也不反色；
/// - 与网速共存：`AppMain` 把当前帧当作 icon 传给 `NetworkSpeedStatusItem.apply`
///   （`iconIsTemplate: false`），合成图走非模板路径，两行文字按外观选黑/白；
/// - 不往按钮里塞子视图：`performClick`、右键菜单与 `panelToggleButton` 依赖这颗
///   按钮原有的 target/action，子视图会抢点击。
@MainActor
final class MenuBarStickerMonitor: ObservableObject {
    struct Frame {
        let image: NSImage
        let delay: TimeInterval
    }

    static let stickerKey = "blinkclip.menuBarSticker.name"
    /// GIF 帧延迟下限（秒）：低于此值的延迟在菜单栏上与 0 无异且浪费定时器。
    static let minimumFrameDelay: TimeInterval = 0.02
    /// 帧延迟缺失（0 或读不到）时的兜底间隔，对应 10fps。
    static let fallbackFrameDelay: TimeInterval = 0.1

    static let shared = MenuBarStickerMonitor()

    @Published private(set) var stickerName: String?
    /// 纯贴纸模式的当前帧：高度归一 18pt、宽度按内容比例自适应（上限 48pt）。
    @Published private(set) var currentFrame: NSImage?
    /// 网速共存模式的当前帧：18×18 方槽（合成图几何锁死 18pt 图标宽）。
    @Published private(set) var currentSquareFrame: NSImage?

    private let defaults: UserDefaults
    private let bundle: Bundle
    private var timer: Timer?
    private let logger = Logger(subsystem: "com.chrisli.blinkclip", category: "menu-bar-sticker")

    init(defaults: UserDefaults = .standard, bundle: Bundle = .main) {
        self.defaults = defaults
        self.bundle = bundle
        let stored = defaults.string(forKey: Self.stickerKey)
        stickerName = Self.isSelectable(stored, in: bundle) ? stored : nil
    }

    deinit {
        timer?.invalidate()
    }

    /// 包内可选贴纸（文件名按字母序，设置页直接列出）。
    static func availableStickers(bundle: Bundle = .main) -> [String] {
        guard let urls = bundle.urls(forResourcesWithExtension: "gif",
                                     subdirectory: "MenuBarStickers") else { return [] }
        return urls.map { $0.deletingPathExtension().lastPathComponent }.sorted()
    }

    /// 选择（nil = 恢复原生模板小标）。名字不在包内时按 nil 处理并写回偏好，
    /// 避免换素材集后留下永远播放不出来的残留值。
    func setSticker(_ name: String?) {
        let next = Self.isSelectable(name, in: bundle) ? name : nil
        defaults.set(next ?? "", forKey: Self.stickerKey)
        guard next != stickerName else { return }
        stickerName = next
        reload()
    }

    /// AppMain 在启动时调用；偏好里没有贴纸时是空操作。
    func start() {
        reload()
    }

    /// 两套解码结果共用同一套帧延迟推进：`frames` 是高度归一版（纯贴纸），
    /// `squareFrames` 是 18×18 方槽版（网速合成），同索引即同一时刻的帧。
    private var squareFrames: [Frame] = []

    private func reload() {
        timer?.invalidate()
        timer = nil
        guard let name = stickerName,
              let url = bundle.url(forResource: name, withExtension: "gif",
                                   subdirectory: "MenuBarStickers"),
              let frames = Self.loadFrames(url: url), !frames.isEmpty else {
            currentFrame = nil
            currentSquareFrame = nil
            squareFrames = []
            return
        }
        squareFrames = Self.loadSquareFrames(url: url) ?? frames
        currentFrame = frames[0].image
        currentSquareFrame = squareFrames[0].image
        schedule(index: 0, frames: frames)
    }

    /// 每帧一个一次性 Timer，按帧自身延迟串起来；比固定频率的 repeating timer
    /// 少省电回调，也不会在长延迟帧上空转。
    private func schedule(index: Int, frames: [Frame]) {
        let raw = frames[index].delay
        let delay = max(Self.minimumFrameDelay, raw > 0 ? raw : Self.fallbackFrameDelay)
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let next = (index + 1) % frames.count
                self.currentFrame = frames[next].image
                self.currentSquareFrame = self.squareFrames.indices.contains(next)
                    ? self.squareFrames[next].image : frames[next].image
                self.schedule(index: next, frames: frames)
            }
        }
    }

    private static func isSelectable(_ name: String?, in bundle: Bundle) -> Bool {
        guard let name, !name.isEmpty, name == URL(fileURLWithPath: name).lastPathComponent else {
            return false
        }
        return bundle.url(forResource: name, withExtension: "gif",
                          subdirectory: "MenuBarStickers") != nil
    }

    // MARK: - 解帧（不隔离：纯 ImageIO，无共享状态）

    /// 解码后的单帧原始像素（RGBA，行 0 = 顶行）。
    private struct RGBAFrame {
        let pixels: [UInt8]
        let width: Int
        let height: Int
        let delay: TimeInterval
    }

    /// 解一个 GIF：逐索引取 `CGImage` 与帧延迟，先按**跨帧并集**裁掉透明边距，
    /// 再按**高度归一**缩进菜单栏。
    ///
    /// - 为什么要裁边：素材画布从 50×50 到 700×700 不等，且不少素材四周留有大片
    ///   透明边距（同一素材各帧的留边还不一样）。内容包围盒取**所有帧的并集**
    ///   （逐帧取会在翅膀一张一合的素材上抖动）。
    /// - 为什么按高度而不是长边归一：素材 aspect 从 0.38（细长火焰）到 2.38
    ///   （横条跑猫）不等。按长边贴 18pt 的话，横条素材会被压到 7–9pt 高，
    ///   菜单栏上明显偏小。按高度归一后所有素材**同高**（视觉上大小一致），
    ///   宽条素材横向展开、由状态项 `variableLength` 自适应占位。
    /// - 宽度上限 48pt：再宽的横幅素材按高度缩放后超宽的，按 48pt 截断比例
    ///   （aspect-fit 进 48×18 的横槽），避免一条贴纸吃掉半个菜单栏。
    /// - 不透明素材（无 alpha，如 `cat-rainbow`）包围盒就是整幅，等效于不裁；
    ///   全透明素材或并集退化成 2px 以下的碎屑时回退整幅，不产出空图。
    nonisolated static func loadFrames(url: URL, pixelsPerPoint: CGFloat = 2) -> [Frame]? {
        guard let decoded = decodeBuffers(url: url) else { return nil }
        return decoded.buffers.map {
            Frame(image: renderHeightNormalized(buffer: $0, crop: decoded.crop,
                                               pixelsPerPoint: pixelsPerPoint),
                  delay: $0.delay)
        }
    }

    /// 只取首帧（设置页缩略图）：裁边与高度归一口径与播放器完全一致，
    /// 九宫格里看到的相对大小就是菜单栏上的相对大小。
    nonisolated static func firstFrameImage(url: URL, pixelsPerPoint: CGFloat = 4) -> NSImage? {
        guard let decoded = decodeBuffers(url: url),
              let first = decoded.buffers.first else { return nil }
        return renderHeightNormalized(buffer: first, crop: decoded.crop,
                                       pixelsPerPoint: pixelsPerPoint)
    }

    nonisolated private static func decodeBuffers(url: URL) -> (buffers: [RGBAFrame], crop: CGRect)? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let count = CGImageSourceGetCount(source)
        guard count > 0 else { return nil }
        var buffers: [RGBAFrame] = []
        var union: CGRect?
        for index in 0..<count {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil),
                  let rgba = rgbaPixels(cgImage: cgImage) else { continue }
            if let bounds = contentBounds(rgba: rgba) {
                union = union?.union(bounds) ?? bounds
            }
            buffers.append(RGBAFrame(pixels: rgba.pixels, width: rgba.width, height: rgba.height,
                                     delay: frameDelay(source: source, index: index)))
        }
        guard !buffers.isEmpty else { return nil }
        // 任一帧不透明时并集已覆盖整幅；全透明（无任何 alpha>8 的像素）时回退整幅。
        let full = CGRect(x: 0, y: 0, width: buffers[0].width, height: buffers[0].height)
        var crop = union ?? full
        if crop.width < 2 || crop.height < 2 { crop = full }
        return (buffers, crop.integral)
    }

    nonisolated private static func frameDelay(source: CGImageSource, index: Int) -> TimeInterval {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
              let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any] else { return 0 }
        if let unclamped = gif[kCGImagePropertyGIFUnclampedDelayTime] as? Double, unclamped > 0 {
            return unclamped
        }
        if let delay = gif[kCGImagePropertyGIFDelayTime] as? Double { return delay }
        return 0
    }

    /// 逐帧解成 RGBA 缓冲（行 0 = 顶行），供包围盒扫描与裁切共用。
    nonisolated private static func rgbaPixels(cgImage: CGImage) -> (pixels: [UInt8], width: Int, height: Int)? {
        let width = cgImage.width
        let height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard pixels.withUnsafeMutableBytes({ pointer -> Bool in
            guard let ctx = CGContext(data: pointer.baseAddress, width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }) else { return nil }
        return (pixels, width, height)
    }

    /// 内容包围盒（alpha > 8 的像素范围，顶行原点）。全透明返回 nil。
    nonisolated private static func contentBounds(rgba: (pixels: [UInt8], width: Int, height: Int)) -> CGRect? {
        let (pixels, width, height) = rgba
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            let rowBase = y * width
            for x in 0..<width {
                if pixels[(rowBase + x) * 4 + 3] > 8 {
                    if x < minX { minX = x }
                    if x > maxX { maxX = x }
                    if y < minY { minY = y }
                    if y > maxY { maxY = y }
                }
            }
        }
        guard maxX >= 0 else { return nil }
        return CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
    }

    /// 裁边后**高度归一**到 18pt：宽度按内容比例自适应（上限 48pt）。
    /// 这是「统一视觉大小」的实现——所有素材在菜单栏上同高，不再有
    /// 「横条素材被压扁成 7pt」的情况。
    nonisolated private static func renderHeightNormalized(buffer: RGBAFrame, crop: CGRect,
                                                           pixelsPerPoint: CGFloat) -> NSImage {
        let heightPoints: CGFloat = 18
        let maxWidthPoints: CGFloat = 48
        let cgImage = cgImageFromRGBA(buffer: buffer)?
            .cropping(to: crop)
            ?? cgImageFromRGBA(buffer: buffer)
        guard let cgImage else { return NSImage(size: NSSize(width: heightPoints, height: heightPoints)) }
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        let aspect = width / height
        var w = heightPoints * aspect
        var h = heightPoints
        if w > maxWidthPoints {   // 超宽横幅：按 48×18 横槽 aspect-fit
            w = maxWidthPoints
            h = maxWidthPoints / aspect
        }
        let pixelW = max(1, Int((w * pixelsPerPoint).rounded()))
        let pixelH = max(1, Int((h * pixelsPerPoint).rounded()))
        guard let context = CGContext(data: nil, width: pixelW, height: pixelH,
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return NSImage(size: NSSize(width: w, height: h))
        }
        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: pixelW, height: pixelH))
        guard let scaled = context.makeImage() else {
            return NSImage(size: NSSize(width: w, height: h))
        }
        let rep = NSBitmapImageRep(cgImage: scaled)
        rep.size = NSSize(width: w, height: h)
        let image = NSImage(size: NSSize(width: w, height: h))
        image.addRepresentation(rep)
        image.cacheMode = .always
        return image
    }

    /// 网速合成图里的贴纸槽：固定 18×18 方槽 aspect-fit（`NetworkSpeedStatusItem`
    /// 的固定几何与源码门锁死了 18pt 图标宽，横条素材在此模式下贴满槽高、
    /// 横向居中裁切进 18pt 宽）。
    nonisolated private static func renderSquareSlot(buffer: RGBAFrame, crop: CGRect,
                                                     pixels: Int) -> NSImage {
        let pointSize: CGFloat = 18
        let cgImage = cgImageFromRGBA(buffer: buffer)?
            .cropping(to: crop)
            ?? cgImageFromRGBA(buffer: buffer)
        guard let cgImage else { return NSImage(size: NSSize(width: pointSize, height: pointSize)) }
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        let scale = min(CGFloat(pixels) / width, CGFloat(pixels) / height)
        guard let context = CGContext(data: nil, width: pixels, height: pixels,
                                      bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return NSImage(size: NSSize(width: pointSize, height: pointSize))
        }
        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: (CGFloat(pixels) - width * scale) / 2,
                                         y: (CGFloat(pixels) - height * scale) / 2,
                                         width: width * scale, height: height * scale))
        guard let scaled = context.makeImage() else {
            return NSImage(size: NSSize(width: pointSize, height: pointSize))
        }
        let rep = NSBitmapImageRep(cgImage: scaled)
        rep.size = NSSize(width: pointSize, height: pointSize)
        let image = NSImage(size: NSSize(width: pointSize, height: pointSize))
        image.addRepresentation(rep)
        image.cacheMode = .always
        return image
    }

    /// 网速共存用的 18×18 方槽帧（口径见 `renderSquareSlot`）。
    nonisolated static func loadSquareFrames(url: URL, pixels: Int = 36) -> [Frame]? {
        guard let decoded = decodeBuffers(url: url) else { return nil }
        return decoded.buffers.map {
            Frame(image: renderSquareSlot(buffer: $0, crop: decoded.crop, pixels: pixels),
                  delay: $0.delay)
        }
    }

    /// 网速共存用的 18×18 方槽首帧。
    nonisolated static func firstSquareFrameImage(url: URL, pixels: Int = 72) -> NSImage? {
        guard let decoded = decodeBuffers(url: url),
              let first = decoded.buffers.first else { return nil }
        return renderSquareSlot(buffer: first, crop: decoded.crop, pixels: pixels)
    }

    nonisolated private static func cgImageFromRGBA(buffer: RGBAFrame) -> CGImage? {
        let data = NSData(bytes: buffer.pixels, length: buffer.pixels.count)
        guard let provider = CGDataProvider(data: data) else { return nil }
        return CGImage(width: buffer.width, height: buffer.height,
                       bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: buffer.width * 4,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true,
                       intent: .defaultIntent)
    }


    // MARK: - 与网速合成图共用的颜色

    /// 贴纸与网速共存时合成图不是模板图，两行文字要自己选颜色：当前 AppKit
    /// 外观属于任一深色系就用白，否则黑。菜单栏外观跟随系统外观，网速开启时
    /// 这张图每秒都会随读数重画，切换外观后最多一帧延迟就能纠正。
    static func rowColor(for appearance: NSAppearance?) -> NSColor {
        let darkNames: [NSAppearance.Name] = [
            .vibrantDark, .accessibilityHighContrastVibrantDark,
            .darkAqua, .accessibilityHighContrastDarkAqua,
        ]
        if appearance?.bestMatch(from: darkNames) != nil { return .white }
        return .black
    }
}

/// 设置页贴纸相关的小图，都走 NSCache：
/// - GIF 首帧缩略图（与播放器同一套跨帧裁边口径，九宫格里看到的即菜单栏取景）；
/// - 菜单栏默认小标的明/暗描色版本（设置页里显示的和菜单栏上是同一个图形）。
enum MenuBarStickerThumbnail {
    private static let cache = NSCache<NSString, NSImage>()

    /// 首帧缩略图；文件不在包内或解不出来时返回 nil（格子显示空白，不阻塞别的格子）。
    static func image(named name: String, bundle: Bundle = .main) -> NSImage? {
        if let hit = cache.object(forKey: name as NSString) { return hit }
        guard let url = bundle.url(forResource: name, withExtension: "gif",
                                   subdirectory: "MenuBarStickers"),
              let image = MenuBarStickerMonitor.firstFrameImage(url: url, pixelsPerPoint: 4) else { return nil }
        cache.setObject(image, forKey: name as NSString)
        return image
    }

    /// 菜单栏默认小标（`ReplicaBrand` 的同一张 18pt 模板 PDF），描成黑或白：
    /// 模板图在 SwiftUI 里不会自动按外观着色，深色设置页上黑图会看不见。
    /// 描色手法与 `branding/BlinkClipAssets/VerifyMenuBar.swift` 的预览一致。
    static func menuBarMarkImage(dark: Bool) -> NSImage {
        let cacheKey = (dark ? "mark-dark" : "mark-light") as NSString
        if let hit = cache.object(forKey: cacheKey) { return hit }
        let template = ReplicaBrand.menuBarImage()
        let size = template.size
        let image = NSImage(size: size, flipped: false) { _ in
            template.draw(in: NSRect(origin: .zero, size: size),
                          from: .zero, operation: .sourceOver, fraction: 1,
                          respectFlipped: true, hints: nil)
            (dark ? NSColor.white : NSColor.black).setFill()
            NSRect(origin: .zero, size: size).fill(using: .sourceIn)
            return true
        }
        image.isTemplate = false
        image.cacheMode = .always
        cache.setObject(image, forKey: cacheKey)
        return image
    }
}
