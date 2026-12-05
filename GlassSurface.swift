// GoldMenuBar — GlassSurface.swift
// Apple Liquid Glass 原生材质桥接
// 编译 SDK 为 MacOSX11.3（无 NSGlassEffectView 头文件），因此在 macOS 26+ 上以运行时反射
// 动态创建原生液态玻璃视图，旧系统自动降级为 NSVisualEffectView 标准材质。

import AppKit
import SwiftUI

// MARK: - 设计令牌（取自 HIG Materials / Color / Typography）

enum GoldTheme {
    /// 面板宽度（菜单栏浮层，桌面端紧凑宽度）
    static let panelWidth: CGFloat = 318
    /// 内容卡片圆角（continuous，与系统材质圆角一致）
    static let cardRadius: CGFloat = 16
    /// 浮动功能层胶囊圆角（= 高度 / 2，形成完全胶囊）
    static let barRadius: CGFloat = 18
    /// 面板外沿圆角
    static let panelRadius: CGFloat = 18

    /// 强调金（仅用于品牌标识与关键操作，节俭施色）
    static let gold = Color(red: 0.96, green: 0.74, blue: 0.22)
    static let goldDeep = Color(red: 0.78, green: 0.52, blue: 0.06)

    /// 涨跌语义色：国内习惯涨红跌绿；使用系统语义色以自动适配深浅色与增强对比
    static let up = Color(NSColor.systemRed)
    static let down = Color(NSColor.systemGreen)
}

/// 无障碍偏好（编译期 SDK 无对应 SwiftUI Environment 键，直接读 AppKit 全局状态）
enum A11y {
    /// 「降低透明度」开启时，材质降级为实色
    static let reduceTransparency = NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
    /// 「减少动态效果」开启时，去掉缩放/弹性动效，仅保留淡入淡出
    static let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
}

// MARK: - 原生液态玻璃表面

/// 原生液态玻璃表面桥接
/// - macOS 26+：AppKit 原生 `NSGlassEffectView`（真实镜面折射 + 自适应外观 + 可选着色与交互弹性）
/// - 旧版 macOS / 开启「降低透明度」：`NSVisualEffectView` 标准材质或实色
struct LiquidGlassSurface: NSViewRepresentable {
    var cornerRadius: CGFloat = GoldTheme.cardRadius
    /// 0 = regular（标准液态玻璃，文字多的组件用）；1 = clear（高通透，仅富媒体背景上用）
    var style: Int = 0
    var tintColor: NSColor? = nil
    /// 开启后玻璃对指针悬停/按压产生透镜响应
    var interactive: Bool = false
    var fallbackMaterial: NSVisualEffectView.Material = .contentBackground
    var fallbackBlending: NSVisualEffectView.BlendingMode = .behindWindow

    func makeNSView(context: Context) -> NSView {
        if !A11y.reduceTransparency,
           let glassClass = NSClassFromString("NSGlassEffectView") as? NSView.Type {
            let v = glassClass.init(frame: .zero)
            applyGlassProperties(to: v)
            return v
        }
        if A11y.reduceTransparency {
            let solid = NSView(frame: .zero)
            solid.wantsLayer = true
            solid.layer?.cornerRadius = cornerRadius
            solid.layer?.cornerCurve = .continuous
            solid.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
            return solid
        }
        let vev = NSVisualEffectView(frame: .zero)
        vev.material = fallbackMaterial
        vev.blendingMode = fallbackBlending
        vev.state = .active
        vev.wantsLayer = true
        vev.layer?.cornerRadius = cornerRadius
        vev.layer?.cornerCurve = .continuous
        vev.layer?.masksToBounds = true
        return vev
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if NSStringFromClass(type(of: nsView)) == "NSGlassEffectView" {
            applyGlassProperties(to: nsView)
        } else if let vev = nsView as? NSVisualEffectView {
            vev.material = fallbackMaterial
            vev.blendingMode = fallbackBlending
            vev.state = .active
            vev.layer?.cornerRadius = cornerRadius
        }
    }

    private func applyGlassProperties(to view: NSView) {
        // 仅设置公开属性：cornerRadius / style / tintColor / effectIsInteractive
        if view.responds(to: NSSelectorFromString("setCornerRadius:")) {
            view.setValue(Double(cornerRadius), forKey: "cornerRadius")
        }
        if view.responds(to: NSSelectorFromString("setStyle:")) {
            view.setValue(style, forKey: "style")
        }
        if view.responds(to: NSSelectorFromString("setTintColor:")) {
            view.setValue(tintColor, forKey: "tintColor")
        }
        if view.responds(to: NSSelectorFromString("setEffectIsInteractive:")) {
            view.setValue(interactive, forKey: "effectIsInteractive")
        }
    }
}

// MARK: - 镜面高光（Liquid Glass 标志性亮顶边：光线打在材质上）

/// 连续圆角镜面高光描边（顶部亮、底部收敛）
struct SpecularStroke: View {
    @Environment(\.colorScheme) private var colorScheme
    var cornerRadius: CGFloat = GoldTheme.cardRadius
    var opacityScale: Double = 1.0
    var lineWidth: CGFloat = 0.9

    var body: some View {
        let topAlpha = (colorScheme == .dark ? 0.36 : 0.80) * opacityScale
        let midAlpha = (colorScheme == .dark ? 0.12 : 0.28) * opacityScale
        let botAlpha = (colorScheme == .dark ? 0.05 : 0.12) * opacityScale
        return RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color.white.opacity(topAlpha), location: 0.0),
                        .init(color: Color.white.opacity(midAlpha), location: 0.45),
                        .init(color: Color.white.opacity(botAlpha), location: 1.0)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: lineWidth
            )
            .allowsHitTesting(false)
    }
}

/// 胶囊镜面高光描边（用于浮动功能层胶囊与胶囊按钮）
struct CapsuleSpecularStroke: View {
    @Environment(\.colorScheme) private var colorScheme
    var opacityScale: Double = 1.0

    var body: some View {
        let topAlpha = (colorScheme == .dark ? 0.40 : 0.86) * opacityScale
        let botAlpha = (colorScheme == .dark ? 0.08 : 0.20) * opacityScale
        return Capsule()
            .strokeBorder(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(topAlpha),
                        Color.white.opacity(botAlpha)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 0.85
            )
            .allowsHitTesting(false)
    }
}

// MARK: - 内容层卡片（标准材质，不叠液态玻璃）

/// 内容层容器：HIG 规定 Liquid Glass 不进内容层，内容层内部用标准材质 / 轻填充区分
struct ContentCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    var padding: CGFloat = 10
    var radius: CGFloat = GoldTheme.cardRadius
    let content: () -> Content

    init(padding: CGFloat = 10,
         radius: CGFloat = GoldTheme.cardRadius,
         @ViewBuilder content: @escaping () -> Content) {
        self.padding = padding
        self.radius = radius
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color(NSColor.controlBackgroundColor)
                        .opacity(A11y.reduceTransparency ? 1.0 : (colorScheme == .dark ? 0.34 : 0.52)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(colorScheme == .dark ? 0.10 : 0.07), lineWidth: 0.5)
            )
    }
}

// MARK: - 浮动功能层胶囊（Liquid Glass：控件/导航层）

/// 浮动液态玻璃胶囊栏：作为独立功能层浮在内容之上
struct GlassBar<Content: View>: View {
    var tint: NSColor? = nil
    var interactive: Bool = false
    let content: () -> Content

    init(tint: NSColor? = nil,
         interactive: Bool = false,
         @ViewBuilder content: @escaping () -> Content) {
        self.tint = tint
        self.interactive = interactive
        self.content = content
    }

    var body: some View {
        content()
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(
                ZStack {
                    LiquidGlassSurface(cornerRadius: GoldTheme.barRadius,
                                       style: 0,
                                       tintColor: tint,
                                       interactive: interactive,
                                       fallbackMaterial: .headerView)
                    CapsuleSpecularStroke()
                }
            )
            // 材质在内容上方投下的柔和阴影，编码层级
            .shadow(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4)
    }
}

// MARK: - 交互反馈

/// 按压即反馈（不等松手）：缩放 + 透明度，连续可打断；「减少动态效果」时降级为纯淡入淡出
struct GlassPressStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.95

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        // 编译 SDK 11.3 无 `.animation(_:value:)`，使用单参 `.animation(_:)` 驱动子树内可动画变化
        return configuration.label
            .scaleEffect(pressed && !A11y.reduceMotion ? pressedScale : 1.0)
            .opacity(pressed ? 0.70 : 1.0)
            .animation(A11y.reduceMotion
                        ? .easeOut(duration: 0.12)
                        : .spring(response: 0.26, dampingFraction: 0.78))
    }
}

/// 圆形图标按钮（刷新 / 退出等工具动作），点击目标 28×28（高于桌面端 20×20 下限）
struct GlassIconButton: View {
    let systemName: String
    var size: CGFloat = 28
    var help: String = ""
    let action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: size, height: size)
                .background(
                    ZStack {
                        Circle().fill(Color.primary.opacity(hovering ? 0.12 : 0.06))
                        Circle().strokeBorder(Color.primary.opacity(0.09), lineWidth: 0.5)
                    }
                )
                .contentShape(Circle())
        }
        .buttonStyle(GlassPressStyle())
        .onHover { hovering = $0 }
        .help(help)
    }
}

// MARK: - 语义化涨跌呈现

/// 涨跌色：涨红跌绿（国内习惯），0 与缺失用中性色
func chgColor(_ v: Double?) -> Color {
    guard let v = v else { return .secondary }
    if v > 0 { return GoldTheme.up }
    if v < 0 { return GoldTheme.down }
    return .secondary
}

/// 涨跌文案：符号 + 数值，带正负号
func chgText(_ v: Double?) -> String {
    guard let v = v else { return "--" }
    let sign = v > 0 ? "+" : ""
    return "\(sign)\(String(format: "%.2f", v))%"
}

/// 涨跌徽标：颜色 + 箭头方向 + 数值三重编码，不单靠颜色传递信息（HIG 无障碍要求）
struct ChangeBadge: View {
    let value: Double?
    var compact: Bool = false

    var body: some View {
        let c = chgColor(value)
        return HStack(spacing: 3) {
            if let v = value, v != 0 {
                Image(systemName: v > 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: compact ? 8.5 : 9.5, weight: .bold))
            }
            Text(chgText(value))
                .font(.system(size: compact ? 11 : 12, weight: .semibold).monospacedDigit())
        }
        .foregroundColor(c)
        .padding(.horizontal, compact ? 6 : 7)
        .padding(.vertical, compact ? 2 : 2.5)
        .background(Capsule().fill(c.opacity(0.13)))
    }
}

// MARK: - 迷你走势曲线（近 6 小时，平滑样条 + 渐变填充）

struct Sparkline: View {
    let values: [Double]
    let color: Color

    var body: some View {
        Group {
            if values.count >= 2 {
                GeometryReader { g in
                    ZStack {
                        fillPath(in: g.size)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        color.opacity(0.22),
                                        color.opacity(0.02)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        linePath(in: g.size)
                            .stroke(color.opacity(0.90),
                                    style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                        if let last = points(in: g.size).last {
                            Circle()
                                .fill(color)
                                .frame(width: 4.5, height: 4.5)
                                .position(last)
                        }
                    }
                }
                .frame(height: 22)
            }
        }
    }

    private func points(in size: CGSize) -> [CGPoint] {
        guard let mn = values.min(), let mx = values.max(), values.count >= 2 else { return [] }
        let rng = max(mx - mn, abs(mx) * 0.0001, 0.0001)
        let w = size.width, h = size.height
        let yTop = CGFloat(3), yBot = h - 3
        return values.enumerated().map { i, v in
            let x = w * CGFloat(i) / CGFloat(values.count - 1)
            let y = yBot - (yBot - yTop) * CGFloat((v - mn) / rng)
            return CGPoint(x: x, y: y)
        }
    }

    /// Catmull-Rom → 三次贝塞尔，生成平滑曲线（避免折线锯齿）
    private func smoothPath(in size: CGSize) -> Path {
        var p = Path()
        let pts = points(in: size)
        guard let first = pts.first else { return p }
        p.move(to: first)
        if pts.count == 2 {
            p.addLine(to: pts[1])
            return p
        }
        for i in 0..<(pts.count - 1) {
            let p0 = pts[max(i - 1, 0)]
            let p1 = pts[i]
            let p2 = pts[i + 1]
            let p3 = pts[min(i + 2, pts.count - 1)]
            let t: CGFloat = 1.0 / 6.0
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) * t, y: p1.y + (p2.y - p0.y) * t)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) * t, y: p2.y - (p3.y - p1.y) * t)
            p.addCurve(to: p2, control1: c1, control2: c2)
        }
        return p
    }

    private func linePath(in size: CGSize) -> Path { smoothPath(in: size) }

    private func fillPath(in size: CGSize) -> Path {
        var p = smoothPath(in: size)
        guard values.count >= 2 else { return p }
        p.addLine(to: CGPoint(x: size.width, y: size.height))
        p.addLine(to: CGPoint(x: 0, y: size.height))
        p.closeSubpath()
        return p
    }
}
