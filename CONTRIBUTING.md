# Contributing to highball-zh

Thank you for helping improve Traditional Chinese (`zh-Hant`) localization for [Highball](https://github.com/gauthierpiarrette/highball).

## Scope & Upstream-First Policy

- **Simplified Chinese (`zh-Hans`)**: Upstream Highball natively ships `zh-Hans` (merged via upstream PR #704 by `digi-TSink`, building on this repository). Please submit Simplified Chinese improvements directly to [gauthierpiarrette/highball](https://github.com/gauthierpiarrette/highball).
- **Traditional Chinese (`zh-Hant`)**: `src/HighballKit/L10nTraditionalChinese.swift` is maintained in upstream's exact dictionary format (`949/949` entries aligned with `v0.10.31` / `main`) so it can be contributed upstream cleanly.
- **Legacy v0.10.10 binary patch**: The prebuilt binaries under `bin/` target **Highball v0.10.10 only** and are frozen for historical reference. Do not remove the version guard in `install.sh` or `uninstall.sh`.

## Translation Guidelines (`zh-Hant`)

1. Follow standard macOS Traditional Chinese terminology (`設定`、`預設`、`資料夾`、`檔案`、`磁碟`、`滑鼠`、`全螢幕`、`環境`、`渲染器`、`記憶體`、`帳戶`、`雲端存檔`、`垃圾桶`、`終端機`、`輔助使用`).
2. Keep English keys, format specifiers (`%@`, `%1$@`, `%2$@`, `%d`, `%lld`, `%%`), leading/trailing spaces, and newlines (`\n`) unchanged.
3. Preserve product and technical names (`Steam`, `Epic`, `GOG`, `Wine`, `DXMT`, `DXVK`, `D3DMetal`, `vkd3d-proton`, `Rosetta`, `Lossless Scaling`, `comet`, `gogdl`, `legendary`, `winetricks`).

## Verification

When updating `L10nTraditionalChinese.swift`, validate against upstream Highball's tooling:
```bash
python3 Scripts/audit-localization.py
swift build
swift test --filter L10nTests
```

## License

By contributing, you agree that your contributions will be licensed under the **GPL-3.0 License** (matching upstream Highball).

---

## 中文简要说明

- **简体中文 (`zh-Hans`)**：上游 Highball 已原生内置简体中文，简体改进请直接向上游 [gauthierpiarrette/highball](https://github.com/gauthierpiarrette/highball) 提交。
- **繁體中文 (`zh-Hant`)**：欢迎修正或同步 `src/HighballKit/L10nTraditionalChinese.swift` 中的繁體词条，请保持与上游 `L10nChinese.swift` 相同的英文键、占位符与换行符，并用上游 `audit-localization.py` 与 `swift test` 验证。
- **安全红线**：`bin/` 历史二进制仅限 `v0.10.10`，请勿绕过或移除 `install.sh` 中的版本检查与版本化备份校验。
