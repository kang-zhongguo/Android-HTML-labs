$ErrorActionPreference = "Stop"

$Port = 8765
$Root = $PSScriptRoot
$HtmlFile = Join-Path $Root "index.html"

# 1. Generate HTML
$html = @'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Android 工具箱</title>
<style>
body {
  font-family: sans-serif;
  background: #f3f5f9;
  padding: 18px;
  max-width: 650px;
  margin: auto;
}
section {
  background: white;
  padding: 16px;
  margin: 14px 0;
  border-radius: 14px;
}
h2 { font-size: 18px; }
.grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
}
a, button {
  display: block;
  padding: 14px 8px;
  text-align: center;
  text-decoration: none;
  color: #222;
  background: #edf1f7;
  border: 0;
  border-radius: 10px;
  font-size: 14px;
}
p { color: #666; font-size: 13px; line-height: 1.6; }
</style>
</head>
<body>

<h1>Android 工具箱</h1>
<p>公开 Android Intent 实验工具</p>

<section>
<h2>系统设置</h2>
<div class="grid">
<a href="intent:#Intent;action=android.settings.SETTINGS;end">系统设置</a>
<a href="intent:#Intent;action=android.settings.APPLICATION_DEVELOPMENT_SETTINGS;end">开发者选项</a>
<a href="intent:#Intent;action=android.settings.MANAGE_APPLICATIONS_SETTINGS;end">应用管理</a>
<a href="intent:#Intent;action=android.settings.MANAGE_DEFAULT_APPS_SETTINGS;end">默认应用</a>
<a href="intent:#Intent;action=android.settings.ACCESSIBILITY_SETTINGS;end">无障碍</a>
<a href="intent:#Intent;action=android.settings.INPUT_METHOD_SETTINGS;end">输入法设置</a>
<a href="intent:#Intent;action=android.settings.WIFI_SETTINGS;end">Wi-Fi</a>
<a href="intent:#Intent;action=android.settings.BLUETOOTH_SETTINGS;end">蓝牙</a>
<a href="intent:#Intent;action=android.settings.DISPLAY_SETTINGS;end">显示设置</a>
<a href="intent:#Intent;action=android.settings.SECURITY_SETTINGS;end">安全设置</a>
</div>
</section>

<section>
<h2>文件管理</h2>
<div class="grid">
<a href="intent:#Intent;action=android.intent.action.OPEN_DOCUMENT;type=*/*;end">选择文件</a>
<a href="intent:#Intent;action=android.intent.action.GET_CONTENT;type=*/*;end">文件选择器</a>
<a href="intent:#Intent;action=android.intent.action.VIEW_DOWNLOADS;end">下载管理</a>
</div>
<p>文件选择由 Android 系统完成，需要用户主动选择。</p>
</section>

<section>
<h2>网页文件测试</h2>
<input type="file" id="files" multiple>
<p id="output">尚未选择文件</p>
<script>
document.getElementById("files").onchange = function() {
  document.getElementById("output").textContent =
    [...this.files].map(f =>
      f.name + " (" + (f.size / 1024).toFixed(1) + " KB)"
    ).join("\\n") || "尚未选择文件";
};
</script>
</section>

<section>
<h2>说明</h2>

<section>

<h2>Via 浏览器工具</h2>
<p>Google Play 版本</p>
<p>包名：mark.via.gp</p>

<div class="grid">

<a href="intent://search#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
在 Via 中打开搜索
</a>

<a href="intent://search?q=ChatGPT#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
Via 搜索 ChatGPT
</a>

<a href="intent://bookmarks#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
Via 书签
</a>

<a href="intent://history#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
Via 历史记录
</a>

<a href="intent://downloader#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
Via 下载管理
</a>

<a href="intent://scanner#Intent;scheme=via;package=mark.via.gp;action=android.intent.action.VIEW;end">
Via 扫码器
</a>

<a href="intent://#Intent;action=android.settings.APPLICATION_DETAILS_SETTINGS;data=package:mark.via.gp;end">
Via 应用信息
</a>

<a href="intent://#Intent;action=android.settings.MANAGE_DEFAULT_APPS_SETTINGS;end">
默认应用设置
</a>

</div>

<p>以上入口需要设备安装 Via，且系统允许对应 Intent 调用。</p>
</section>
<p>不同 Android 版本和厂商系统对 Intent 的支持不同。网页不能保证所有设置页面都能打开，也不能绕过设备管理员策略。</p>
</section>

</body>
</html>
'@

Set-Content -LiteralPath $HtmlFile -Value $html -Encoding UTF8

Write-Host ""
Write-Host "HTML 已生成: $HtmlFile" -ForegroundColor Green

# 2. Get local IPv4 addresses
$IPs = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object {
        $_.IPAddress -notlike "127.*" -and
        $_.IPAddress -notlike "169.254.*" -and
        $_.AddressState -eq "Preferred"
    } |
    Select-Object -ExpandProperty IPAddress -Unique

Write-Host ""
Write-Host "手机连接同一 Wi-Fi 后访问：" -ForegroundColor Yellow

foreach ($IP in $IPs) {
    Write-Host "http://${IP}:$Port/" -ForegroundColor Cyan
}

# 3. Start a built-in .NET TCP HTTP server
$Listener = [System.Net.Sockets.TcpListener]::new(
    [System.Net.IPAddress]::Any, $Port
)

try {
    $Listener.Start()
    Write-Host ""
    Write-Host "服务器运行中，按 Ctrl+C 停止。" -ForegroundColor Green

    while ($true) {
        $Client = $Listener.AcceptTcpClient()
        $Stream = $Client.GetStream()

        try {
            $Reader = [System.IO.StreamReader]::new(
                $Stream,
                [System.Text.Encoding]::ASCII
            )

            $RequestLine = $Reader.ReadLine()

            # Consume remaining HTTP headers
            while ($true) {
                $Line = $Reader.ReadLine()
                if ([string]::IsNullOrEmpty($Line)) { break }
            }

            if ($RequestLine -match '^(GET|HEAD) /(?:\?.*)? HTTP/') {
                $Bytes = [System.IO.File]::ReadAllBytes($HtmlFile)
                $Status = "200 OK"
                $Body = $Bytes
            } else {
                $Status = "404 Not Found"
                $Body = [System.Text.Encoding]::UTF8.GetBytes("Not Found")
            }

            $Header = "HTTP/1.1 $Status`r`n" +
                      "Content-Type: text/html; charset=utf-8`r`n" +
                      "Content-Length: $($Body.Length)`r`n" +
                      "Connection: close`r`n`r`n"

            $HeaderBytes = [System.Text.Encoding]::ASCII.GetBytes($Header)
            $Stream.Write($HeaderBytes, 0, $HeaderBytes.Length)

            if ($RequestLine -notmatch '^HEAD ') {
                $Stream.Write($Body, 0, $Body.Length)
            }

            Write-Host $RequestLine
        }
        finally {
            $Stream.Dispose()
            $Client.Close()
        }
    }
}
finally {
    $Listener.Stop()
}

