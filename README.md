# HuEditor

> 一个**单文件、零依赖、全平台兼容**的嵌入式 Markdown 编辑器。

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](HuEditor.html)
[![Size](https://img.shields.io/badge/size-42KB-orange.svg)](HuEditor.html)

HuEditor 将全部 CSS、JS、Markdown 解析引擎内联到一个 HTML 文件中，无需任何外部 CDN、前端框架或构建工具，即可在 Web 网页、移动 App WebView、桌面客户端、小程序甚至嵌入式设备中直接运行。

---

## ✨ 为什么选 HuEditor？与主流编辑器的核心差异

| 特性 | HuEditor | Editor.md / EasyMDE | Toast UI Editor | Vditor / Milkdown |
|---|---|---|---|---|
| **部署形态** | 单个 HTML 文件，直接复制即用 | 需要引入 CSS/JS、依赖 jQuery/Zepto | 需要 npm 安装与构建 | 需要 npm + 大量依赖 |
| **外部依赖** | **零依赖**，纯原生 HTML/CSS/JS | 依赖 jQuery、Codemirror 等 | 依赖 React / 打包工具 | 依赖 Vue/React、KaTeX、Prism 等 |
| **体积** | **约 42 KB**，远小于 250 KB 上限 | 通常数百 KB 至数 MB | 通常数百 KB 以上 | 通常 1 MB 以上 |
| **嵌入成本** | iframe / WebView 一行代码即可 | 需配置资源路径、主题、插件 | 需适配框架构建流程 | 需完整前端工程化环境 |
| **跨语言 API** | 内置 `GlobalMD` + `postMessage` + JS Bridge，**所有后端语言 / 原生客户端都能双向调用** | 仅前端 JS API | 仅前端 JS API | 仅前端 JS API |
| **终端覆盖** | Web、Android、iOS、Electron、Tauri、Flutter、小程序、鸿蒙、嵌入式 Web 容器 | 主要面向 Web | 主要面向 Web | 主要面向现代前端项目 |
| **功能定位** | 只做三件事：**编辑、实时预览、文件上传**，无冗余功能 | 附带大量插件与扩展 | 功能丰富但相对臃肿 | 偏向现代化协作编辑 |

### 🎯 HuEditor 的核心优势

1. **极致轻量**：单文件仅 42 KB，秒级加载，长文本编辑不卡顿。
2. **真正零依赖**：不依赖 Vue、React、jQuery、Angular，也不依赖任何 CDN 资源。
3. **全终端通用**：无论你的后端是 PHP、Java、Python、Go、Node.js 还是 .NET；无论客户端是 Android WebView、iOS WKWebView、Electron、Tauri、Flutter、UniApp 还是微信小程序，都能无缝嵌入。
4. **标准化跨语言 API**：通过全局对象 `GlobalMD`，任何宿主程序都可以同步或异步地读写编辑器内容、配置上传接口、拦截上传、接收上传结果。
5. **完整的 Markdown 支持**：兼容 CommonMark 0.30 标准，同时内置表格、任务清单、代码高亮、LaTeX 公式、脚注、目录等扩展语法。
6. **无冗余功能**：没有登录、云盘、广告、模板市场、PDF/Word 导出等干扰，只专注编辑本身。
7. **MIT 开源协议**：可自由用于个人或商业项目。

---

## 📦 快速开始

### 1. 下载单文件

直接下载仓库中的 [HuEditor.html](HuEditor.html) 即可使用。

### 2. 在网页中嵌入

```html
<iframe id="editor" src="HuEditor.html" style="width:100%;height:600px;border:1px solid #e2e8f0;"></iframe>

<script>
const frame = document.getElementById('editor');

// 等待编辑器就绪
window.addEventListener('message', e => {
  if (e.data && e.data.type === 'HuEditorReady') {
    // 配置上传接口
    frame.contentWindow.postMessage({
      type: 'setUploadConfig',
      payload: { apiUrl: 'upload.php', authToken: 'your-token' }
    }, '*');
  }
});

// 读取内容
function getMarkdown() {
  return frame.contentWindow.GlobalMD.getContent();
}
</script>
```

### 3. 打开即用

在本地启动任意静态服务器后访问 `HuEditor.html`：

```bash
python3 -m http.server 8765
# 然后打开 http://127.0.0.1:8765/HuEditor.html
```

---

## 🛠️ 功能特性

### Markdown 语法支持

- **CommonMark 0.30 完整语法**：标题、段落、列表、引用、代码、链接、图片、强调、删除线、水平分割线等。
- **扩展语法**：
  - 多级有序/无序列表与任务清单 `- [x]`
  - 多列表格与对齐
  -  fenced 代码块 + 缩进代码块 + 语法高亮
  - LaTeX 行内/块级公式
  - 脚注 `[^1]`
  - 锚点目录 `[TOC]`
  - 文字高亮 `==text==`
  - 图片、视频、附件链接

### 可视化工具栏

- 标题 H1/H2/H3
- 加粗、斜体、删除线、高亮
- 无序/有序/任务列表、引用、分割线
- 表格、行内代码、代码块、公式
- 文本左/中/右对齐
- 图片/视频/文档上传入口
- 双栏 / 仅编辑 / 仅预览 视图切换

### 文件上传

- 独立入口：图片、视频、文档附件
- 可配置：单文件大小限制、格式白名单/黑名单
- 支持自定义请求头 Token
- 上传进度条、成功自动插入 Markdown、失败弹窗提示
- 完整生命周期回调：`onUploadBefore` / `onUploadSuccess`

---

## 🌐 跨语言 API

HuEditor 通过全局对象 `GlobalMD` 暴露统一接口：

```js
GlobalMD.getContent();                    // 读取 Markdown 源码
GlobalMD.setContent('# 标题\n\n正文');      // 写入内容
GlobalMD.clear();                         // 清空编辑器
GlobalMD.setUploadConfig(apiUrl, token);  // 设置上传接口
GlobalMD.onUploadBefore((file, cb) => {   // 上传前置拦截
  cb(file.size < 5 * 1024 * 1024);
});
GlobalMD.onUploadSuccess((url, info) => { // 上传成功回调
  console.log(info.name, url);
});
```

更多集成示例请查看：

- [PHP iframe 嵌入](examples/php-iframe.html)
- [Android Kotlin WebView](examples/android-kotlin.kt)
- [iOS Swift WKWebView](examples/ios-swift.swift)
- [Flutter WebView](examples/flutter-dart.dart)
- [Tauri 桌面端](examples/tauri-example.html)
- [Electron 桌面端](examples/electron-example.html)
- [API 使用说明书](docs/API.md)

---

## 📁 项目结构

```
HuEditor/
├── HuEditor.html          # 核心编辑器（单文件，全部内联）
├── upload.php             # PHP 后端上传接口示例
├── LICENSE                # MIT 许可证
├── README.md              # 本文件
├── docs/
│   └── API.md             # API 使用说明书
├── examples/
│   ├── php-iframe.html    # PHP 网页嵌入示例
│   ├── android-kotlin.kt  # Android WebView 示例
│   ├── ios-swift.swift    # iOS WKWebView 示例
│   ├── flutter-dart.dart  # Flutter WebView 示例
│   ├── tauri-example.html # Tauri 桌面端示例
│   └── electron-example.html # Electron 示例
└── .trae/documents/
    ├── HuEditor-PRD.md    # 产品需求文档
    └── HuEditor-Tech.md   # 技术架构文档
```

---

## 📝 开源协议

本项目采用 [MIT 协议](LICENSE) 开源，可自由用于个人学习、商业项目或二次开发。

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request。如果你将 HuEditor 集成到了自己的项目中，也欢迎分享使用经验。

---

## 📮 联系

- 仓库地址：[https://gitee.com/youruihu/hueditor](https://gitee.com/youruihu/hueditor)
- 作者：youruihu

> 让 Markdown 编辑像复制一个文件一样简单。
