# HuEditor 技术架构文档

## 1. 架构设计

```mermaid
flowchart TB
    subgraph Host["宿主程序"]
        A["PHP / Java / Python / Go / Node.js / .NET / Ruby"]
        B["Android WebView / iOS WKWebView"]
        C["Electron / Tauri / Flutter / UniApp"]
    end

    subgraph Editor["HuEditor 单文件 HTML"]
        D["原生 HTML5 + CSS3 + JavaScript"]
        E["可视化工具栏 Toolbar"]
        F["编辑区 Editor（textarea）"]
        G["预览区 Preview（DOM）"]
        H["Markdown 解析引擎"]
        I["文件上传模块 Uploader"]
        J["GlobalMD 全局 API"]
    end

    subgraph Backend["后端接口（示例）"]
        K["upload.php"]
        L["任意后端语言实现"]
    end

    A -->|iframe / WebView| D
    B -->|JS Bridge| D
    C -->|JS Bridge| D
    D --> E
    D --> F
    D --> G
    F -->|input| H
    H --> G
    E --> F
    E --> I
    I -->|POST + Token| K
    I --> J
    D --> J
    J --> Host
```

## 2. 技术说明

- **前端**：原生 HTML5、CSS3、ES2015+ JavaScript，无 Vue/React/jQuery/Angular 等框架依赖。
- **渲染引擎**：基于 CommonMark 0.30 的自定义解析器，扩展支持表格、任务清单、脚注、目录、代码高亮、LaTeX 数学公式。
- **代码高亮**：轻量级基于 TextMate-like 的简易着色器，不依赖 highlight.js / Prism.js，保持单文件体积 ≤ 250KB。
- **公式渲染**：将 `$...$` 与 `$$...$$` 转换为 DOM 结构并做基础排版，复杂公式由宿主按需接入专业库。
- **上传模块**：基于原生 `XMLHttpRequest`/`fetch`，支持 `FormData`，暴露完整生命周期回调。
- **嵌入方式**：通过 `<iframe>` 或 WebView 加载 `HuEditor.html`，外部通过 `GlobalMD` 对象或 `window.postMessage` 调用。

## 3. 文件结构

```text
hueditor/
├── HuEditor.html              # 单文件 Markdown 编辑器（核心交付物）
├── upload.php                 # PHP 通用后端上传接口示例
├── examples/
│   ├── php-iframe.html        # PHP 网页 iframe 嵌入示例
│   ├── android-kotlin.kt      # Android Kotlin WebView 交互示例
│   ├── ios-swift.swift        # iOS Swift WKWebView 交互示例
│   ├── flutter-dart.dart      # Flutter WebView 交互示例
│   ├── tauri-example.html     # Tauri 嵌入示例
│   └── electron-example.html  # Electron 嵌入示例
└── docs/
    └── API.md                 # API 使用说明书
```

## 4. API 定义

### 4.1 前端全局对象 `GlobalMD`

| 方法 | 入参 | 返回值 | 使用场景 |
|------|------|--------|----------|
| `getContent()` | 无 | `string` | 外部程序同步读取当前 Markdown 原文 |
| `setContent(text)` | `text: string` | 无 | 外部程序传入文本并填充编辑器 |
| `clear()` | 无 | 无 | 一键清空编辑器内容 |
| `setUploadConfig(apiUrl, authToken)` | `apiUrl: string`, `authToken: string` | 无 | 动态修改上传接口与鉴权 Token |
| `onUploadBefore(file, callback)` | `file: File`, `callback: (ok: boolean, msg?: string) => void` | 无 | 上传前置拦截，外部自定义校验 |
| `onUploadSuccess(url, fileInfo)` | `url: string`, `fileInfo: object` | 无 | 上传完成回调，外部可捕获资源地址 |

### 4.2 后端上传接口约定

- **请求**：`POST {apiUrl}`，Content-Type: `multipart/form-data`。
- **字段名**：`file`。
- **请求头**：可附加 `Authorization: Bearer {authToken}` 等自定义头。
- **成功响应**：HTTP 200，JSON `{ code: 0, data: { url: 'https://...', name: '...', size: 1234 } }`。
- **失败响应**：HTTP 200/400，JSON `{ code: 非0, message: '错误说明' }`。

## 5. 兼容性

- **浏览器**：Chrome 60+、Firefox 60+、Safari 12+、Edge 79+、WebView 组件。
- **平台**：Windows / macOS / Linux / Android / iOS / 鸿蒙。
- **载体**：任意后端模板、Android/iOS 原生、Flutter/Tauri/Electron/UniApp 等桌面/移动端 Web 容器。

## 6. 体积与性能预算

- **总大小**：单文件 `HuEditor.html` ≤ 250KB（含 CSS/JS/解析引擎，Gzip 后更小）。
- **长文本**：采用 textarea 直接编辑 + 防抖渲染，万字以上无明显卡顿。
- **渲染策略**：输入停止 200ms 后触发预览刷新，避免持续阻塞主线程。
