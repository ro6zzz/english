# English Speaking Companion - PowerShell Server
# No Python needed! Uses Windows built-in .NET HttpListener
# Double-click this file or run in PowerShell

$ErrorActionPreference = "Stop"
$port = 8080
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path

# Get local IP
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch "Loopback|vEthernet|Hyper-V|WSL" -and $_.IPAddress -ne "127.0.0.1" } | Select-Object -First 1).IPAddress
if (-not $ip) { $ip = "localhost" }

Write-Host ""
Write-Host "    英语口语练习 - English Speaking Companion" -ForegroundColor Cyan
Write-Host "  ========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  电脑访问: http://localhost:${port}" -ForegroundColor Green
Write-Host "  手机访问: http://${ip}:${port}" -ForegroundColor Green
Write-Host ""
Write-Host "  在 iPhone Safari 打开后: 分享 -> 添加到主屏幕" -ForegroundColor Yellow
Write-Host "  关闭此窗口即停止服务" -ForegroundColor Yellow
Write-Host ""

# Map file extensions to MIME types
$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".md"   = "text/markdown; charset=utf-8"
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://+:${port}/")
$listener.Start()

Write-Host "  [OK] 服务器已启动，等待连接..." -ForegroundColor Gray
Write-Host ""

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    $localPath = $request.Url.LocalPath.TrimStart('/')
    if ($localPath -eq "") { $localPath = "index.html" }
    $filePath = Join-Path $folder $localPath

    if (Test-Path $filePath -PathType Leaf) {
        $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
        $mime = $mimeTypes[$ext]
        if (-not $mime) { $mime = "application/octet-stream" }

        $response.ContentType = $mime
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $response.ContentLength64 = $bytes.Length
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
        $response.StatusCode = 404
        $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $response.OutputStream.Write($msg, 0, $msg.Length)
    }

    $response.Close()
}

$listener.Stop()
