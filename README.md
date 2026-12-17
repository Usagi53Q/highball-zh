# Highball 中文汉化补丁 (简体中文 & 繁體中文)

> **English summary:** Chinese localization for [Highball](https://github.com/gauthierpiarrette/highball), a Wine-based Windows game launcher for Apple Silicon Macs. This repository's Simplified Chinese work became the foundation for upstream's native zh-Hans (merged in upstream PR #704 by `digi-TSink`, Nov 21, 2026, 936 entries, crediting this repo); current Highball releases (v0.10.31, 949 zh-Hans entries) ship zh-Hans natively, so Simplified Chinese users should use the upstream app directly. Traditional Chinese (zh-Hant) is still missing upstream — this repo now holds the complete 949/949 zh-Hant lexicon aligned with upstream v0.10.31 / `main`, ready to be contributed upstream.
>
> **⚠️ Compatibility warning:** the prebuilt binary patch in this repo targets **Highball v0.10.10 only**. Do NOT install it on newer versions — it would replace the newer binary with the old one. `install.sh` now refuses to run on unsupported versions.

<p align="left">
  <img src="https://img.shields.io/badge/Platform-macOS%2014%2B%20(Apple%20Silicon)-000000?style=flat-square&logo=apple&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/Prebuilt%20Patch-v0.10.10%20Only-dc2626?style=flat-square" alt="Prebuilt Patch Version" />
  <img src="https://img.shields.io/badge/zh--Hant%20Lexicon-949%2F949%20(v0.10.31)-10b981?style=flat-square" alt="zh-Hant Progress" />
  <img src="https://img.shields.io/badge/License-GPL--3.0-f59e0b?style=flat-square" alt="License" />
</p>

---

## 当前状态与重要说明

1. **简体中文 (`zh-Hans`) 用户请直接使用上游官方原版**：
   - 社区贡献者 `digi-TSink` 以本仓库（`Usagi53Q/highball-zh`）的简体中文翻译为基础，向上游提交了 [PR #704](https://github.com/gauthierpiarrette/highball/pull/704)（936 条，正文致谢本仓库，已于 2026-11-21 合并）。
   - 上游最新正式版 **Highball v0.10.31** 已原生内置 **949 条**简体中文界面。**简体中文用户无需再安装任何第三方补丁，直接下载官方原版即可。**
2. **繁體中文 (`zh-Hant`) 补齐进度（基线：上游 v0.10.31 / `main` `ed0b0a0`）**：
   - 上游截至 `v0.10.31` / `main` 尚未内置繁體中文（`zh-Hant`）。
   - 本仓库已完成全部缺失 **417 条**繁體中文词条补齐，现已与上游 `L10nChinese.swift`（**949/949 条，100.0%**）完全对齐，词典存放于 [`src/HighballKit/L10nTraditionalChinese.swift`](src/HighballKit/L10nTraditionalChinese.swift)，按台湾/港澳 macOS 惯用语编写并已通过上游 `Scripts/audit-localization.py`、`swift build` 与 `swift test` 验证，等待维护者确认后向上游提交 PR。
3. **预编译二进制补丁安全限制（仅限 v0.10.10）**：
   - 本仓库 `bin/` 目录下的预编译二进制补丁**仅适用于 Highball v0.10.10**。
   - **切勿在 v0.10.10 以上的版本上使用本补丁**，否则会将新版二进制降级覆盖为旧版。
   - `install.sh` 现已内置严格的版本门槛（通过 `PlistBuddy` 读取 `CFBundleShortVersionString`）及版本化备份检查（`Highball.orig.version`）：检测到非 `v0.10.10` 或陈旧/无版本标记备份时，将直接打印中英双语警告并拒绝执行（`exit 1`）。

---

## 历史版本（仅限 v0.10.10）安装与卸载

> 仅当你明确在使用 **Highball v0.10.10** 时才需要运行以下脚本；使用新版 Highball 时脚本会自动拦截退出。

```bash
git clone https://github.com/Usagi53Q/highball-zh.git
cd highball-zh
chmod +x install.sh uninstall.sh

# 安装简体中文版（仅限 v0.10.10）
./install.sh --zh-hans

# 安裝繁體中文版（僅限 v0.10.10）
./install.sh --zh-hant
```

### 恢复原版 / 卸载补丁

```bash
./uninstall.sh
```

卸载脚本同样会核对备份版本号（`Highball.orig.version`），防止在应用升级后误将旧版备份覆盖到新版应用。

---

## 仓库目录结构

```text
highball-zh/
├── bin/                                    # 历史预编译二进制（仅限 Highball v0.10.10，切勿用于新版）
│   ├── Highball                            # 默认预编译二进制（v0.10.10）
│   ├── zh-Hans/Highball                    # 简体中文回退版（v0.10.10）
│   └── zh-Hant/Highball                    # 繁體中文回退版（v0.10.10）
├── src/
│   ├── HighballKit/
│   │   ├── L10nTraditionalChinese.swift    # 对齐上游 v0.10.31 / main 的完整 949 条繁體中文词典（待向上游提 PR）
│   │   ├── GamePageCopy.swift              # 历史 v0.10.10 动态文案汉化源码
│   │   ├── ActivityText.swift              # 历史 v0.10.10 传输进度格式
│   │   └── Recovery.swift                  # 历史 v0.10.10 异常恢复引导汉化
│   └── HighballApp/
│       ├── L10n.swift                      # 历史 v0.10.10 简繁双语词典（533 条）
│       ├── ActivityStrip.swift
│       ├── HighballApp.swift
│       └── SettingsView.swift
├── entitlements.plist                      # 麦克风音频输入权限签名配置
├── install.sh                              # 带 v0.10.10 版本门槛与版本化备份保护的安装脚本
├── uninstall.sh                            # 带版本校验的卸载还原脚本
├── LICENSE                                 # GPL-3.0 开源许可证（与上游一致）
└── README.md                               # 项目说明文档
```

---

## 致谢与开源许可

- 上游项目：[gauthierpiarrette/highball](https://github.com/gauthierpiarrette/highball)
- 上游原生简体中文合入：[PR #704](https://github.com/gauthierpiarrette/highball/pull/704)（由 `digi-TSink` 提交并致谢本仓库为翻译基础，于 2026-11-21 合并）
- 本项目遵循与上游一致的 **GPL-3.0 License** 开源许可协议。
