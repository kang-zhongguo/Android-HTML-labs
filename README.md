# Android-HTML-labs

方便各种设备（学校 AI 屏、学习机等）靠支持 collect 跳转的浏览器打开**原生设置、开发者选项、无障碍**的方法。

## 使用方法

1. 在 Windows 电脑上双击 `Start.cmd`；
2. 脚本会生成 `index.html` 并在 **8765** 端口启动局域网服务，同时打印可访问的地址；
3. 手机 / 学习机 / AI 屏连接同一 Wi-Fi，在浏览器直接键入「**ipconfig 获取的 IP 地址 + 脚本显示的端口**」即可进入主页面，例如：

   ```
   http://192.168.1.10:8765
   ```

> 无法访问时，以管理员身份运行 `On lan.txt` 中的命令，放行防火墙 8765 端口（仅限专用网络）。

## 在线版

无需局域网，直接用设备浏览器访问（任选其一）：

- GitHub Pages: <https://kang-zhongguo.github.io/Android-HTML-labs-site/>
- Netlify: <https://android-html-labs-site.netlify.app/>
- Vercel: <https://android-html-labs-site.vercel.app/>
- Cloudflare: <https://android-html-labs-site.kangzhongguo.workers.dev/>

## 功能一览

| 分类 | 入口 |
|---|---|
| 系统设置 | 系统设置 / 开发者选项 / 无障碍 / 应用管理 / 默认应用 / 输入法设置 / Wi-Fi / 蓝牙 / 显示 / 安全 |
| 文件管理 | 系统文件选择器（OPEN_DOCUMENT / GET_CONTENT）/ 下载管理 |
| Via 浏览器 | 搜索、书签、历史记录、下载管理、扫码器、应用信息（需安装 Via，包名 `mark.via.gp`） |
| 其他 | 网页端文件选择测试 |

## 文件说明

| 文件 | 作用 |
|---|---|
| `Start.cmd` | 一键启动（调起 `server.ps1`） |
| `server.ps1` | 生成 `index.html`，并用 .NET TcpListener 提供局域网 HTTP 服务（端口 8765） |
| `html.html` | 工具箱页面源文件（内容与生成的 `index.html` 一致） |
| `On lan.txt` | 防火墙放行命令（需管理员运行） |

## 说明与限制

- 页面基于 Android `intent://` URI 实现，不同 Android 版本和厂商系统对 Intent 的支持不同；
- 网页不能保证所有设置页面都能打开，也不能绕过设备管理员策略；
- 需要浏览器支持 intent / collect 跳转（如 Via、Chrome 等），部分厂商自带浏览器会拦截。

## 检索提示

（搜狗输入法-隐私政策-微博SDK-鸿蒙SDK（直接跳转下载浏览器）、AndroidSDK-跳转Github，可搜索本项目）
