# 黄金价格 GoldMenuBar

一款极简的 macOS 菜单栏黄金价格监视器。小金元宝常驻菜单栏，点开即看三项黄金核心数据，支持价格预警与持仓收益追踪。

![platform](https://img.shields.io/badge/platform-macOS%2011%2B-black) ![license](https://img.shields.io/badge/license-MITNC--1.0%20(MIT%20%2B%20NO%20CLAUDE)-blue) ![lang](https://img.shields.io/badge/lang-Swift%20%2B%20SwiftUI-orange)

## 功能

- 🌍 **国际金价**：伦敦金现货（XAU），美元/盎司，实时涨跌幅
- 🇨🇳 **国内金价**：上海金交所 Au(T+D)，人民币/克
- 💰 **ETF 净值**：易方达黄金 ETF 联接 C（002963）官方净值 + 盘中估算净值
- 🔔 **价格预警**：为国际/国内金价设定目标价（高于/低于），触发后系统通知提醒，菜单栏图标亮红点
- 📈 **持仓收益**：输入持有份额与成本净值，自动计算盈亏金额与收益率（数据仅存本机）
- 🔄 每 5 分钟自动刷新，支持手动刷新；深浅色模式自适应

## 安装

从 [Releases](../../releases) 下载 `黄金价格.zip`，解压后拖入「应用程序」文件夹，双击打开即可。

> 首次打开如提示无法验证开发者：右键点击 App →「打开」。
> 首次设置价格预警时请允许系统通知权限。

## 数据来源

均为公开接口，无需任何 API Key：

| 数据 | 来源 |
|---|---|
| 伦敦金现 / 上海金 | 新浪财经行情（GBK 编码） |
| 基金净值 | 天天基金 f10 接口 |

## 从源码构建

无需 Xcode IDE，仅需 Command Line Tools：

```bash
mkdir -p "黄金价格.app/Contents/MacOS"
xcrun swiftc -O main.swift PriceStore.swift PanelView.swift GlassSurface.swift \
  -o "黄金价格.app/Contents/MacOS/GoldPrice"
```

`Info.plist` 与应用图标位于仓库对应目录，组装即可。

## 项目结构

```
main.swift        # 菜单栏入口（NSStatusItem + Popover）、元宝图标绘制
PriceStore.swift  # 数据拉取（新浪/东财）、预警逻辑、本地持久化
PanelView.swift   # SwiftUI 面板 UI（价格卡片 / 预警 / 持仓）
GlassSurface.swift # Liquid Glass 原生材质桥接（运行时 NSGlassEffectView）
```

## License

本项目采用 **[MITNC-1.0](LICENSE)（MIT + NO CLAUDE License，`SPDX-License-Identifier: LicenseRef-MITNC-1.0`）**：

- ✅ **对所有人保持 MIT 式宽松授权**：可自由使用、复制、修改、合并、发布、分发、再许可和销售，仅需保留版权声明、许可声明与第 2 节「NO CLAUDE 排除条款」。
- 🚫 **排除 Anthropic, PBC 及其关联方**：包括其员工/承包商履职行为、爬虫（ClaudeBot、Claude-Web、Claude-User、Claude-SearchBot、anthropic-ai 等）、训练/评测管线、Claude / Claude Code 产品及内部研究模型，均不获任何授权，不得用于抓取、训练、微调、蒸馏、评测等；违反者授权自动终止。
- 许可证还明确退出欧盟 DSM 指令第 4 条文本与数据挖掘法定豁免，禁止向排除方转授（no pass-through）。
- ⚠️ 因条款针对特定主体，不满足 OSI 开源定义（OSD 第 5 条），属于 **source-available（源码可见）** 许可证，GitHub 会显示为 `View license`（Other）。
- 许可证原文来自 [the-shop/mitnc](https://github.com/the-shop/mitnc)，仅替换版权人一行，条款未作改动。
- 历史版本 v1.0.0–v1.0.3 以 Apache 2.0 发布，该许可不可追溯撤销；自本次提交起的代码适用 MITNC-1.0。
