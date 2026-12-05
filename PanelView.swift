// GoldMenuBar — PanelView.swift
// 弹出面板 UI（Apple Liquid Glass 设计语言重构版）
//
// 层级结构（遵循 HIG Materials）：
//   · 功能层（液态玻璃）：顶部标题胶囊、底部状态胶囊 —— 浮在内容之上，独立功能层
//   · 内容层（标准材质）：行情卡片 / 价格预警 / 我的持仓 —— 内容层内部不叠液态玻璃
//   · 语义色：涨红跌绿（国内习惯），并叠加箭头方向，不单靠颜色传信息

import SwiftUI
import AppKit

// MARK: - 行情卡片

/// 主行情卡片（大数值 + 可选近 6 小时走势曲线）
struct PriceCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let value: String
    let chg: Double?
    var history: [Double] = []

    var body: some View {
        ContentCard {
            VStack(alignment: .leading, spacing: 5) {
                // 标题行：图标 + 名称 + 涨跌徽标
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 14)
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                    Spacer(minLength: 4)
                    ChangeBadge(value: chg)
                }

                // 主数值：层级靠字重 + 字号 + 行高组合编码，强调优先加字重
                Text(value)
                    .font(.system(size: 25, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                if history.count >= 2 {
                    Sparkline(values: history, color: chgColor(chg))
                        .padding(.top, 1)
                }

                Text(subtitle)
                    .font(.system(size: 10.5))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

/// 紧凑行情卡片（窄列版，用于并排展示辅助指标）
/// 窄列下标题与徽标同行会截断，故改为四行：标题 / 数值 / 涨跌徽标 / 口径说明
struct CompactPriceCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let value: String
    let chg: Double?

    var body: some View {
        ContentCard(padding: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Image(systemName: icon)
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 13)
                    Text(title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                ChangeBadge(value: chg, compact: true)
                Text(subtitle)
                    .font(.system(size: 9.5))
                    .foregroundColor(Color(NSColor.tertiaryLabelColor))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
    }
}

// MARK: - 分区标题

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            if let t = trailing {
                Text(t)
                    .font(.system(size: 10))
                    .foregroundColor(Color(NSColor.tertiaryLabelColor))
            }
            Spacer()
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - 价格预警行

struct AlertRow: View {
    let label: String
    let unit: String
    @Binding var setting: AlertSetting
    let active: Bool

    var body: some View {
        HStack(spacing: 8) {
            // 状态指示：触发时红点 + 光晕，未触发为中性分隔色
            ZStack {
                if active {
                    Circle()
                        .fill(Color(NSColor.systemRed).opacity(0.22))
                        .frame(width: 13, height: 13)
                }
                Circle()
                    .fill(active ? Color(NSColor.systemRed) : Color(NSColor.tertiaryLabelColor))
                    .frame(width: 7, height: 7)
            }
            .frame(width: 14, height: 14)

            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.primary)

            Spacer(minLength: 2)

            // 方向切换：胶囊按钮，点击目标 26×22
            Button(action: {
                setting.direction = setting.direction == .above ? .below : .above
            }) {
                Text(setting.direction == .above ? "≥" : "≤")
                    .font(.system(size: 12, weight: .bold).monospacedDigit())
                    .foregroundColor(.primary)
                    .frame(width: 26, height: 22)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(Color.primary.opacity(0.07))
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.09), lineWidth: 0.5)
                        }
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(GlassPressStyle())
            .help("切换「高于 / 低于」触发方向")

            TextField("目标价", text: Binding(
                get: { setting.target == 0 ? "" : String(format: "%.2f", setting.target) },
                set: { setting.target = Double($0.replacingOccurrences(of: ",", with: ".")) ?? 0 }
            ))
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .font(.system(size: 11.5).monospacedDigit())
            .frame(width: 72)

            Text(unit)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .frame(width: 10, alignment: .leading)

            Toggle("", isOn: $setting.enabled)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle())
                .controlSize(.small)
        }
    }
}

// MARK: - 主面板

struct PanelView: View {
    @ObservedObject var store: PriceStore
    @State private var savedFlash = false
    @Environment(\.colorScheme) private var colorScheme

    /// 保存持仓并释放输入框焦点
    private func saveHoldings() {
        store.sharesText = store.sharesText.trimmingCharacters(in: .whitespaces)
        store.costText = store.costText.trimmingCharacters(in: .whitespaces)
        NSApp.keyWindow?.makeFirstResponder(nil)
        savedFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { savedFlash = false }
    }

    var body: some View {
        // Swift 5.4 的 ViewBuilder 单闭包上限为 10 个子视图，故按语义分区拆成若干计算属性
        VStack(spacing: 8) {
            headerBar
            errorBanner
            pricesSection
            alertSection
            holdingsSection
            footerBar
        }
        .padding(11)
        .frame(width: GoldTheme.panelWidth)
        .background(PanelBackdrop())
        .onAppear { store.fetchAll() }
    }

    // ── 功能层：顶部标题胶囊（Liquid Glass）──
    private var headerBar: some View {
        GlassBar {
            HStack(spacing: 8) {
                IngotGlyph()
                    .frame(width: 16, height: 16)
                Text("黄金价格")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.primary)
                Spacer()
                if store.loading {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 28, height: 28)
                } else {
                    GlassIconButton(systemName: "arrow.clockwise",
                                    help: "立即刷新行情") {
                        store.fetchAll()
                    }
                }
            }
        }
    }

    // ── 错误提示：图标 + 文案双重编码，不单靠颜色 ──
    private var errorBanner: some View {
        Group {
            if let err = store.errorText, store.usdPerOz == nil, store.nav == nil {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10.5))
                    Text(err)
                        .font(.system(size: 11))
                        .lineLimit(2)
                }
                .foregroundColor(Color(NSColor.systemOrange))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
        }
    }

    // ── 内容层：行情 ──
    // 层级：带 6 小时走势的两张主卡在上，无走势的两个指标并排在下，减少面板总高
    private var pricesSection: some View {
        VStack(spacing: 6) {
            SectionHeader(title: "行情", trailing: "实时")

            PriceCard(
                icon: "globe",
                title: "国际金价 · 伦敦金现",
                subtitle: "美元 / 盎司 · 现货黄金",
                value: store.usdPerOz.map { String(format: "$%.2f", $0) } ?? "--",
                chg: store.usdChgPct,
                history: store.histUsd
            )

            PriceCard(
                icon: "chart.line.uptrend.xyaxis",
                title: "易方达黄金ETF · 159934",
                subtitle: "场内实时价格" + (store.navDate.map { " · \($0)" } ?? ""),
                value: store.nav.map { String(format: "¥%.3f", $0) } ?? "--",
                chg: store.navChgPct,
                history: store.histEtf
            )

            HStack(alignment: .top, spacing: 8) {
                CompactPriceCard(
                    icon: "building.columns.fill",
                    title: "国内金价",
                    subtitle: "元 / 克 · Au(T+D)",
                    value: store.cnyPerGram.map { String(format: "¥%.2f", $0) } ?? "--",
                    chg: store.cnyChgPct
                )
                CompactPriceCard(
                    icon: "doc.text.fill",
                    title: "002963 净值",
                    subtitle: store.fundNavDate.map { "\($0) · T-1" } ?? "联接C · T-1",
                    value: store.fundNav.map { String(format: "¥%.4f", $0) } ?? "--",
                    chg: store.fundNavChgPct
                )
            }
        }
    }

    // ── 内容层：价格预警 ──
    private var alertSection: some View {
        VStack(spacing: 6) {
            SectionHeader(title: "价格预警", trailing: "达标即通知")

            ContentCard {
                VStack(alignment: .leading, spacing: 8) {
                    AlertRow(label: "国际金价", unit: "$",
                             setting: $store.alertUsd, active: store.usdAlertActive)
                    Divider().opacity(0.5)
                    AlertRow(label: "国内金价", unit: "¥",
                             setting: $store.alertCny, active: store.cnyAlertActive)
                }
            }
        }
    }

    // ── 内容层：我的持仓 ──
    private var holdingsSection: some View {
        VStack(spacing: 6) {
            SectionHeader(title: "我的持仓", trailing: "持仓盈亏")

            ContentCard {
                VStack(alignment: .leading, spacing: 8) {
                    // 收益摘要：金额为主，涨跌幅为辅；金额不参与压缩，避免货币符号被挤到单独一行
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        if let p = store.profit {
                            Text(String(format: "¥%+.2f", p))
                                .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundColor(chgColor(p))
                                .lineLimit(1)
                                .fixedSize()
                        } else {
                            Text("¥--")
                                .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .fixedSize()
                        }
                        if let pp = store.profitPct {
                            ChangeBadge(value: pp, compact: true)
                        }
                        Spacer(minLength: 0)
                    }

                    HStack(spacing: 8) {
                        LabeledField(title: "持有份额", text: $store.sharesText)
                        LabeledField(title: "成本价", text: $store.costText)
                    }

                    HStack(spacing: 8) {
                        Text("按 002963 净值" + (store.fundNavDate.map { " \($0)" } ?? "") + " 结算 · 本机保存")
                            .font(.system(size: 9.5))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer(minLength: 4)
                        SaveButton(saved: savedFlash, action: saveHoldings)
                    }
                }
            }
        }
    }

    // ── 功能层：底部状态胶囊（Liquid Glass）──
    private var footerBar: some View {
        GlassBar {
            HStack(spacing: 8) {
                if let t = store.lastUpdate {
                    Circle()
                        .fill(Color(NSColor.systemGreen))
                        .frame(width: 6, height: 6)
                    Text("更新于 " + Self.fmt(t))
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundColor(.secondary)
                } else if store.loading {
                    Text("获取中…")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                } else {
                    Text("尚未更新")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("曲线为近6小时走势")
                    .font(.system(size: 10))
                    .foregroundColor(Color(NSColor.tertiaryLabelColor))
                GlassIconButton(systemName: "power", help: "退出应用") {
                    NSApp.terminate(nil)
                }
            }
        }
    }

    private static func fmt(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f.string(from: d)
    }
}

// MARK: - 面板底层

/// 面板底层材质：让 NSPopover 呈现通透材质，遵循「降低透明度」无障碍偏好
struct PanelBackdrop: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let v = NSVisualEffectView(frame: .zero)
        v.material = .popover
        v.blendingMode = .behindWindow
        v.state = .active
        return v
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if let v = nsView as? NSVisualEffectView { v.state = .active }
    }
}

// MARK: - 品牌元宝字形（与菜单栏图标同源的圆角元宝，用于标题胶囊）

struct IngotGlyph: View {
    var body: some View {
        GeometryReader { g in
            ingotPath(in: g.size)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 1.00, green: 0.86, blue: 0.42),
                            Color(red: 0.86, green: 0.60, blue: 0.10)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }

    /// 元宝轮廓（与菜单栏图标同源的圆角造型；Swift 5.4 的 ViewBuilder 内不可写 let，故拆为函数）
    private func ingotPath(in size: CGSize) -> Path {
        let s = min(size.width, size.height) / 18.0
        var p = Path()
        p.move(to: CGPoint(x: 2.2 * s, y: 8.0 * s))
        p.addCurve(to: CGPoint(x: 6.4 * s, y: 10.1 * s),
                   control1: CGPoint(x: 3.4 * s, y: 8.1 * s),
                   control2: CGPoint(x: 4.7 * s, y: 9.6 * s))
        p.addCurve(to: CGPoint(x: 11.6 * s, y: 10.1 * s),
                   control1: CGPoint(x: 7.6 * s, y: 8.4 * s),
                   control2: CGPoint(x: 10.4 * s, y: 8.4 * s))
        p.addCurve(to: CGPoint(x: 15.8 * s, y: 8.0 * s),
                   control1: CGPoint(x: 13.3 * s, y: 9.6 * s),
                   control2: CGPoint(x: 14.6 * s, y: 8.1 * s))
        p.addCurve(to: CGPoint(x: 9.0 * s, y: 13.8 * s),
                   control1: CGPoint(x: 15.3 * s, y: 11.4 * s),
                   control2: CGPoint(x: 12.6 * s, y: 13.8 * s))
        p.addCurve(to: CGPoint(x: 2.2 * s, y: 8.0 * s),
                   control1: CGPoint(x: 5.4 * s, y: 13.8 * s),
                   control2: CGPoint(x: 2.7 * s, y: 11.4 * s))
        p.closeSubpath()
        return p
    }
}

// MARK: - 带标签输入框

struct LabeledField: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
            TextField(title, text: $text)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.system(size: 12).monospacedDigit())
        }
    }
}

// MARK: - 保存按钮（关键操作：金色着色胶囊，节俭施色）

struct SaveButton: View {
    let saved: Bool
    let action: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if saved {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9.5, weight: .bold))
                }
                Text(saved ? "已保存" : "保存")
                    .font(.system(size: 11.5, weight: .semibold))
            }
            .foregroundColor(GoldTheme.goldDeep)
            .padding(.horizontal, 13)
            .frame(height: 26)
            .background(
                ZStack {
                    Capsule().fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 1.00, green: 0.90, blue: 0.56),
                                Color(red: 0.97, green: 0.80, blue: 0.36)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    Capsule().strokeBorder(Color.white.opacity(hovering ? 0.85 : 0.6), lineWidth: 0.8)
                }
            )
            .contentShape(Capsule())
        }
        .buttonStyle(GlassPressStyle(pressedScale: 0.96))
        .onHover { hovering = $0 }
        .help("保存持仓并释放输入框焦点")
    }
}
