# HuEditor API 使用说明书

HuEditor 通过全局对象 `GlobalMD` 向宿主程序暴露所有操作接口，同时支持 `postMessage` 与 JS Bridge 两种通信方式，可无缝嵌入 iframe、WebView、Electron、Tauri、Flutter、小程序等环境。

---

## 一、前端全局对象 `GlobalMD`

在 HuEditor.html 加载完成后，浏览器全局作用域会自动生成 `window.GlobalMD` 对象。宿主程序可通过以下方式访问：

```js
// iframe 同域场景
const api = document.getElementById('editorFrame').contentWindow.GlobalMD;
const md = api.getContent();
```

### 1. `GlobalMD.version`

| 项目 | 说明 |
|------|------|
| 类型 | `string` |
| 说明 | 当前编辑器版本号，例如 `"1.0.0"`。 |
| 示例 | `console.log(GlobalMD.version);` |

---

### 2. `GlobalMD.getContent()`

| 项目 | 说明 |
|------|------|
| 入参 | 无 |
| 返回值 | `string`：当前编辑器中的 Markdown 源码 |
| 使用场景 | 需要读取用户编辑内容并保存到后端数据库、本地文件或进行提交校验。 |

**示例：**

```js
const markdown = GlobalMD.getContent();
console.log('当前字数：', markdown.length);
```

---

### 3. `GlobalMD.setContent(text)`

| 项目 | 说明 |
|------|------|
| 入参 | `text: string`：要写入编辑器的 Markdown 文本 |
| 返回值 | 无 |
| 使用场景 | 初始化编辑器内容、打开已有文档、从后端拉取内容后回填。 |

**示例：**

```js
GlobalMD.setContent('# 标题\n\n正文内容');
```

---

### 4. `GlobalMD.clear()`

| 项目 | 说明 |
|------|------|
| 入参 | 无 |
| 返回值 | 无 |
| 使用场景 | 一键清空编辑器，例如新建文档或重置表单。 |

**示例：**

```js
GlobalMD.clear();
```

---

### 5. `GlobalMD.setUploadConfig(apiUrl, authToken)`

| 项目 | 说明 |
|------|------|
| 入参 | `apiUrl: string`：上传接口地址；`authToken: string`：鉴权 Token（可选） |
| 返回值 | 无 |
| 使用场景 | 动态配置上传目标地址与身份凭证，通常在进入页面或用户登录后调用。 |

**示例：**

```js
GlobalMD.setUploadConfig('https://your-domain.com/upload.php', 'your-secret-token');
```

> 上传时会以 `Authorization: Bearer {authToken}` 请求头附带 Token。

---

### 6. `GlobalMD.onUploadBefore(file, callback)`

| 项目 | 说明 |
|------|------|
| 入参 | `file: File`：待上传文件对象；`callback(ok: boolean)`：继续/阻止上传 |
| 返回值 | 无 |
| 使用场景 | 上传前置拦截，可在弹窗确认、自定义校验、压缩图片后决定是否继续上传。 |

**示例（同步返回）：**

```js
GlobalMD.onUploadBefore((file) => {
  if (file.size > 5 * 1024 * 1024) {
    alert('单文件不得超过 5MB');
    return false; // 阻止上传
  }
  return true; // 继续上传
});
```

**示例（异步回调）：**

```js
GlobalMD.onUploadBefore((file, callback) => {
  compressImage(file).then(blob => {
    // 将压缩后的 blob 替换到 file 对象（如需）
    callback(true);
  }).catch(() => callback(false));
});
```

---

### 7. `GlobalMD.onUploadSuccess(url, fileInfo)`

| 项目 | 说明 |
|------|------|
| 入参 | `url: string`：上传成功后返回的文件 URL；`fileInfo: object`：包含 `name`、`size`、`type` |
| 返回值 | 无 |
| 使用场景 | 捕获上传结果，便于宿主程序记录附件列表、更新业务数据或二次处理。 |

**示例：**

```js
GlobalMD.onUploadSuccess((url, fileInfo) => {
  console.log('上传成功：', fileInfo.name, url, fileInfo.size);
  // 将附件信息同步到业务表单
});
```

---

## 二、兼容方法

为方便不同宿主程序集成，`GlobalMD` 同时提供以下别名：

| 方法 | 别名 | 说明 |
|------|------|------|
| `getContent()` | `getMarkdown()` | 读取 Markdown 源码 |
| `setContent(text)` | `setMarkdown(text)` | 写入 Markdown 源码 |

---

## 三、`postMessage` 双向通信

当 HuEditor 嵌入 `<iframe>` 或跨域 WebView 时，宿主可通过 `postMessage` 调用上述接口，编辑器也会主动向宿主发送 `HuEditorReady` 就绪消息。

### 3.1 宿主向编辑器发送消息

```js
const frame = document.getElementById('editorFrame');

// 写入内容
frame.contentWindow.postMessage({
  type: 'setContent',
  payload: '# 标题\n\n正文'
}, '*');

// 设置上传配置
frame.contentWindow.postMessage({
  type: 'setUploadConfig',
  payload: { apiUrl: '../upload.php', authToken: 'your-secret-token' }
}, '*');
```

### 3.2 支持的 `type` 字段

| type | payload | 说明 |
|------|---------|------|
| `getContent` / `getMarkdown` | 无 | 读取内容，需配合 `id` 获取返回值 |
| `setContent` / `setMarkdown` | `string` | 写入内容 |
| `clear` | 无 | 清空编辑器 |
| `setUploadConfig` | `{ apiUrl, authToken }` | 设置上传配置 |
| `insertText` | `string` | 在编辑器末尾追加文本 |

### 3.3 带返回值的调用

```js
const frame = document.getElementById('editorFrame');
const id = 'req_' + Date.now();

window.addEventListener('message', e => {
  if (e.data && e.data.id === id) {
    console.log('编辑器内容：', e.data.data);
  }
});

frame.contentWindow.postMessage({ id, type: 'getContent' }, '*');
```

### 3.4 编辑器主动发送的消息

| 消息类型 | 数据 | 说明 |
|----------|------|------|
| `HuEditorReady` | `{ version }` | 编辑器初始化完成，可安全调用 API |

---

## 四、JS Bridge 兼容

### 4.1 Android WebView

前端通过 `window.Android` 调用原生方法（需原生侧 `addJavascriptInterface(EditorBridge(), "Android")`）：

```js
// 上传成功后通知原生
GlobalMD.onUploadSuccess((url, fileInfo) => {
  if (window.Android) {
    window.Android.onUploadSuccess(url, fileInfo.name);
  }
});
```

### 4.2 iOS WKWebView

前端通过 `window.webkit.messageHandlers.iosBridge.postMessage(...)` 发送消息，原生侧实现 `WKScriptMessageHandler` 接收。

### 4.3 Flutter WebView

前端通过 `window.flutterBridge.postMessage(...)` 发送消息；Flutter 侧通过 `addJavaScriptChannel('flutterBridge', ...)` 接收。

### 4.4 Flutter InAppWebView

HuEditor 初始化时会自动检测 `window.flutter_inappwebview.callHandler` 并发送 `HuEditorReady` 消息。

---

## 五、后端上传接口约定

### 5.1 请求

- **Method**：`POST`
- **Content-Type**：`multipart/form-data`
- **字段名**：`file`
- **可选请求头**：`Authorization: Bearer {authToken}`

### 5.2 成功响应

```json
{
  "code": 0,
  "message": "上传成功",
  "data": {
    "url": "https://your-domain.com/uploads/20260101/xxx.jpg",
    "name": "photo.jpg",
    "size": 123456
  }
}
```

### 5.3 失败响应

```json
{
  "code": 1,
  "message": "错误说明"
}
```

---

## 六、快速集成示例

### iframe（PHP/网页）

```html
<iframe id="editor" src="HuEditor.html"></iframe>
<script>
window.addEventListener('message', e => {
  if (e.data.type === 'HuEditorReady') {
    document.getElementById('editor').contentWindow.GlobalMD
      .setUploadConfig('upload.php', 'token');
  }
});
</script>
```

### Tauri / Electron

将 `HuEditor.html` 作为本地资源加载，通过 `postMessage` 或 `GlobalMD` 直接读写，结合主进程命令实现文件保存。
