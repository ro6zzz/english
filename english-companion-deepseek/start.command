#!/bin/bash
cd "$(dirname "$0")"
echo ""
echo "  🗣️  英语口语练习 - English Speaking Companion"
echo "  ========================================"
echo ""

PORT=8080

# Try Python
if command -v python3 &> /dev/null; then
    echo "  ✅ 正在启动服务器..."
    echo ""
    LOCAL_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)
    echo "  📱 手机访问：http://${LOCAL_IP}:${PORT}"
    echo "  💻 电脑访问：http://localhost:${PORT}"
    echo ""
    python3 -m http.server $PORT
elif command -v python &> /dev/null; then
    echo "  ✅ 正在启动服务器..."
    echo ""
    LOCAL_IP=$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1)
    echo "  📱 手机访问：http://${LOCAL_IP}:${PORT}"
    echo "  💻 电脑访问：http://localhost:${PORT}"
    echo ""
    python -m http.server $PORT
else
    echo "  ❌ 未找到 Python，请先安装 Python"
    echo "  macOS 通常自带 Python3，在终端运行：python3 --version"
    echo "  如果提示安装 Xcode 命令行工具，请同意安装后重试"
    exit 1
fi
