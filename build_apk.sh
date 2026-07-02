#!/bin/bash
# 安有医权益查询 App - APK 构建脚本
# 用法: bash build_apk.sh

set -e

echo "=== 1. 安装依赖 ==="
flutter pub get

echo ""
echo "=== 2. 代码分析 ==="
flutter analyze

echo ""
echo "=== 3. 构建 Android APK (debug) ==="
flutter build apk --debug

echo ""
echo "=== 构建完成 ==="
echo "APK 位置: build/app/outputs/flutter-apk/app-debug.apk"
