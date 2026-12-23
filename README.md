# 黄金价格 GoldMenuBar

一款极简的 macOS 菜单栏黄金价格监视器。小金元宝常驻菜单栏，点开即看三项黄金核心数据，支持价格预警与持仓收益追踪。

![platform](https://img.shields.io/badge/platform-macOS%2011%2B-black) ![license](https://img.shields.io/badge/license-MIT--NC-blue) ![lang](https://img.shields.io/badge/lang-Swift%20%2B%20SwiftUI-orange)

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

本项目采用 [MIT License with NonCommercial Restriction (MIT-NC)](LICENSE)：

- ✅ **非商业使用免费**：个人使用、学术研究、教学、非商业性质的非营利用途均可自由使用、修改与分发。
- ❌ **禁止未授权商业使用**：销售软件、集成进收费产品/服务、对外商业 SaaS、企业内商业运营使用等，须事先获得作者（smartqrc）书面授权。
- ⚠️ 说明：MIT-NC 为 MIT 附加非商业条款的自定义许可证（非 SPDX 标准标识，GitHub 会显示为 `View license`），因包含用途限制，严格意义上属于「源码可见（source-available）」许可证而非 OSI 定义的开源许可证。
- 历史版本 v1.0.0–v1.0.3 以 Apache 2.0 发布，该许可不可追溯撤销；自本次提交起的代码适用 MIT-NC。
