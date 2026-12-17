#!/bin/bash
# Highball 中文汉化补丁卸载与原版恢复脚本
set -e

SUPPORTED_VERSION="0.10.10"
APP_PATH="${HIGHBALL_APP_PATH:-/Applications/Highball.app}"
MACOS_DIR="$APP_PATH/Contents/MacOS"
RES_DIR="$APP_PATH/Contents/Resources"
INFO_PLIST="$APP_PATH/Contents/Info.plist"
TARGET_BIN="$MACOS_DIR/Highball"
BACKUP_BIN="$MACOS_DIR/Highball.orig"
BACKUP_VERSION_FILE="$MACOS_DIR/Highball.orig.version"
BUNDLE_ID="app.highball.Highball"

echo "=================================================="
echo "  Highball 中文汉化补丁卸载程序"
echo "=================================================="

if [ ! -d "$APP_PATH" ]; then
    echo "[错误 / Error] 未找到 $APP_PATH"
    exit 1
fi

INSTALLED_VERSION="$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$INFO_PLIST" 2>/dev/null || true)"

if [ -f "$BACKUP_BIN" ]; then
    BACKUP_VERSION=""
    if [ -f "$BACKUP_VERSION_FILE" ]; then
        BACKUP_VERSION="$(tr -d '[:space:]' < "$BACKUP_VERSION_FILE" 2>/dev/null || true)"
    fi
    if [ -n "$BACKUP_VERSION" ] && [ "$BACKUP_VERSION" != "$INSTALLED_VERSION" ]; then
        echo "[错误 / Error] 备份文件 Highball.orig 记录的版本 (v${BACKUP_VERSION}) 与当前应用版本 (v${INSTALLED_VERSION:-unknown}) 不一致，拒绝还原以免降级或破坏应用。"
        echo "[Error] Backup version (v${BACKUP_VERSION}) does not match installed app version (v${INSTALLED_VERSION:-unknown}). Refusing to restore; please reinstall official Highball instead."
        exit 1
    fi
    if [ -z "$BACKUP_VERSION" ] && [ "$INSTALLED_VERSION" != "$SUPPORTED_VERSION" ]; then
        echo "[错误 / Error] 检测到无版本标记的旧备份 Highball.orig，且当前应用版本为 v${INSTALLED_VERSION:-unknown}（非 v${SUPPORTED_VERSION}），拒绝盲目还原。"
        echo "[Error] Found unversioned Highball.orig on Highball v${INSTALLED_VERSION:-unknown} (expected v${SUPPORTED_VERSION}). Refusing to restore; please reinstall official Highball instead."
        exit 1
    fi
fi

if [ "$APP_PATH" = "/Applications/Highball.app" ] && pgrep -x "Highball" > /dev/null; then
    echo "-> 正在关闭运行中的 Highball..."
    killall "Highball" || true
    sleep 1
fi

if [ -f "$BACKUP_BIN" ]; then
    echo "-> 正在从 Highball.orig 恢复原版程序..."
    mv -f "$BACKUP_BIN" "$TARGET_BIN"
    rm -f "$BACKUP_VERSION_FILE"
    chmod +x "$TARGET_BIN"
else
    echo "-> 未找到备份文件 Highball.orig，将仅重置语言偏好为英文。"
    defaults write "$BUNDLE_ID" HighballLanguage -string "en"
fi

rm -rf "$RES_DIR/zh-Hans.lproj" "$RES_DIR/zh-Hant.lproj" 2>/dev/null || true
defaults delete "$BUNDLE_ID" HighballLanguage 2>/dev/null || true
defaults delete "$BUNDLE_ID" AppleLanguages 2>/dev/null || true

echo "=================================================="
echo "  已成功恢复原版 Highball！"
echo "=================================================="
