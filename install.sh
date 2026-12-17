#!/bin/bash
# Highball 中文汉化补丁（简体中文 & 繁體中文）一键安装脚本
set -e

SUPPORTED_VERSION="0.10.10"
APP_PATH="${HIGHBALL_APP_PATH:-/Applications/Highball.app}"
MACOS_DIR="$APP_PATH/Contents/MacOS"
RES_DIR="$APP_PATH/Contents/Resources"
INFO_PLIST="$APP_PATH/Contents/Info.plist"
TARGET_BIN="$MACOS_DIR/Highball"
BACKUP_BIN="$MACOS_DIR/Highball.orig"
BACKUP_VERSION_FILE="$MACOS_DIR/Highball.orig.version"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ENTITLEMENTS="$SCRIPT_DIR/entitlements.plist"
BUNDLE_ID="app.highball.Highball"

echo "=================================================="
echo "  Highball 中文汉化补丁安装程序 (简体中文 / 繁體中文)"
echo "=================================================="

# 解析命令行参数
LANG_CHOICE=""
for arg in "$@"; do
    case "$arg" in
        --zh-hans|--hans|-s|1)
            LANG_CHOICE="zh-Hans"
            ;;
        --zh-hant|--hant|-t|2)
            LANG_CHOICE="zh-Hant"
            ;;
    esac
done

# 1. 检查应用是否存在（在任何交互或修改操作之前）
if [ ! -d "$APP_PATH" ]; then
    echo "[错误 / Error] 未找到 $APP_PATH，请先安装原版应用。"
    echo "               $APP_PATH not found. Please install Highball first."
    exit 1
fi

# 2. 严格版本检查：本仓预编译二进制补丁仅支持 Highball v0.10.10
INSTALLED_VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$INFO_PLIST" 2>/dev/null || true)"
if [ -z "$INSTALLED_VERSION" ] || [ "$INSTALLED_VERSION" != "$SUPPORTED_VERSION" ]; then
    echo ""
    echo "[错误 / Error] 检测到 Highball 版本为 ${INSTALLED_VERSION:-unknown}，本补丁仅支持 v${SUPPORTED_VERSION}！"
    echo "  - 切勿在新版 Highball 上安装此预编译二进制补丁，否则会将新版二进制降级覆盖为旧版导致异常。"
    echo "  - 上游新版 Highball 已原生内置简体中文（zh-Hans），简体中文用户请直接使用官方原版。"
    echo "  - 繁體中文（zh-Hant）补齐工作正在进行中，敬请关注仓库更新。"
    echo ""
    echo "[Error] Detected Highball version '${INSTALLED_VERSION:-unknown}'. This binary patch supports v${SUPPORTED_VERSION} ONLY."
    echo "  - Do NOT install this patch on newer Highball versions; it would downgrade and overwrite the newer binary."
    echo "  - Newer upstream Highball releases ship native Simplified Chinese (zh-Hans) — Simplified Chinese users should use the upstream app directly."
    echo "  - Traditional Chinese (zh-Hant) alignment is in progress."
    echo ""
    exit 1
fi
echo "-> 已确认 Highball 版本: v${INSTALLED_VERSION}"

# 若未通过参数指定，则提示选择
if [ -z "$LANG_CHOICE" ]; then
    echo ""
    echo "请选择要安装的中文语言版本 / 請選擇要安裝的語言版本："
    echo "  1) 简体中文 (Simplified Chinese) [默认]"
    echo "  2) 繁體中文 (Traditional Chinese)"
    echo ""
    if [ -t 0 ]; then
        read -p "请输入选项 [1/2，默认 1]: " USER_INPUT
    else
        USER_INPUT="1"
    fi
    case "$USER_INPUT" in
        2|t|T|hant|zh-Hant)
            LANG_CHOICE="zh-Hant"
            ;;
        *)
            LANG_CHOICE="zh-Hans"
            ;;
    esac
fi

if [ "$LANG_CHOICE" = "zh-Hant" ]; then
    LANG_LABEL="繁體中文 (zh-Hant)"
    PATCH_BIN="$SCRIPT_DIR/bin/zh-Hant/Highball"
else
    LANG_LABEL="简体中文 (zh-Hans)"
    PATCH_BIN="$SCRIPT_DIR/bin/zh-Hans/Highball"
    if [ ! -f "$PATCH_BIN" ]; then
        PATCH_BIN="$SCRIPT_DIR/bin/Highball"
    fi
fi

echo "-> 已选择语言版本: $LANG_LABEL"

# 3. 检查补丁文件是否存在
if [ ! -f "$PATCH_BIN" ]; then
    echo "[错误 / Error] 未找到汉化二进制文件: $PATCH_BIN"
    exit 1
fi

# 4. 校验并处理原始可执行文件备份（记录版本号，拒绝沿用陈旧或无版本标记的备份）
if [ -f "$BACKUP_BIN" ]; then
    BACKUP_VERSION=""
    if [ -f "$BACKUP_VERSION_FILE" ]; then
        BACKUP_VERSION="$(tr -d '[:space:]' < "$BACKUP_VERSION_FILE" 2>/dev/null || true)"
    fi
    if [ -z "$BACKUP_VERSION" ] || [ "$BACKUP_VERSION" != "$INSTALLED_VERSION" ]; then
        echo ""
        echo "[错误 / Error] 检测到陈旧或未记录版本号的备份文件: $BACKUP_BIN (备份版本: ${BACKUP_VERSION:-unknown}，当前版本: ${INSTALLED_VERSION})。"
        echo "  - 为防止沿用过期备份导致还原或覆盖出错，已中止安装。"
        echo "  - 请先确认原版应用完整性，清理旧的 Highball.orig 备份（或重新安装官方 v${SUPPORTED_VERSION}）后再重试。"
        echo ""
        echo "[Error] Found a stale or unversioned backup: $BACKUP_BIN (backup version: ${BACKUP_VERSION:-unknown}, current app: ${INSTALLED_VERSION})."
        echo "  - Refusing to reuse an unverified/mismatched backup. Please remove the stale backup or reinstall official Highball v${SUPPORTED_VERSION} first."
        echo ""
        exit 1
    fi
    echo "-> 检测到与当前版本 (v${INSTALLED_VERSION}) 匹配的备份 Highball.orig，跳过备份。"
fi

# 5. 关闭正在运行的 Highball（仅在全部前置安全检查通过后执行）
if [ "$APP_PATH" = "/Applications/Highball.app" ] && pgrep -x "Highball" > /dev/null; then
    echo "-> 正在关闭运行中的 Highball..."
    killall "Highball" || true
    sleep 1
fi

# 6. 若尚无备份，则备份原始可执行文件并记录对应版本号
if [ ! -f "$BACKUP_BIN" ]; then
    echo "-> 正在备份原版二进制文件至 Highball.orig (记录版本 v${INSTALLED_VERSION})..."
    cp -p "$TARGET_BIN" "$BACKUP_BIN"
    printf '%s\n' "$INSTALLED_VERSION" > "$BACKUP_VERSION_FILE"
fi

# 5. 创建语言资源目录以启用 macOS 原生中文菜单栏
mkdir -p "$RES_DIR/zh-Hans.lproj" "$RES_DIR/zh-Hant.lproj"

# 6. 替换汉化二进制文件并配置语言偏好
echo "-> 正在写入 $LANG_LABEL 汉化版二进制文件..."
cp "$PATCH_BIN" "$TARGET_BIN"
chmod +x "$TARGET_BIN"

defaults write "$BUNDLE_ID" HighballLanguage -string "$LANG_CHOICE"
defaults write "$BUNDLE_ID" AppleLanguages -array "$LANG_CHOICE"

# 7. 重新签名二进制文件并清理隔离属性
echo "-> 正在对应用进行本地重签名..."
xattr -cr "$APP_PATH" 2>/dev/null || true
if [ -f "$ENTITLEMENTS" ]; then
    codesign --force --sign - --entitlements "$ENTITLEMENTS" "$TARGET_BIN"
else
    codesign --force --sign - "$TARGET_BIN"
fi

# 8. 修复已下载的 Wine 11 (x64-crossover26.3-*) 引擎清单遗漏 steamwebhelper.exe 参数导致 Steam 黑屏的问题
ENGINES_DIR="$HOME/Library/Application Support/Highball/engines"
if [ -d "$ENGINES_DIR" ] && command -v python3 >/dev/null 2>&1; then
    python3 - "$ENGINES_DIR" <<'PYEOF'
import glob, json, os, sys
engines_dir = sys.argv[1]
for p in glob.glob(os.path.join(engines_dir, "x64-crossover26.3-*", "manifest.json")):
    try:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
        app_defs = data.setdefault("appDefaults", {})
        if "steamwebhelper.exe" not in app_defs:
            app_defs["steamwebhelper.exe"] = {
                "CommandLineAppend": "--no-sandbox --in-process-gpu --disable-gpu"
            }
            with open(p, "w", encoding="utf-8") as f:
                json.dump(data, f, indent=2)
                f.write("\n")
    except Exception:
        pass
PYEOF
fi

echo "=================================================="
echo "  汉化补丁 [${LANG_LABEL}] 安装完成！"
echo "  现在可以直接打开 Highball 体验完整中文界面。"
echo "=================================================="
