package com.example.hueditor

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.appcompat.app.AppCompatActivity

/**
 * HuEditor Android Kotlin WebView 嵌入示例
 * 功能：加载 HuEditor.html，并通过 JS Bridge 与编辑器双向通信。
 */
class MainActivity : AppCompatActivity() {

    private lateinit var webView: WebView

    @SuppressLint("SetJavaScriptEnabled", "AddJavascriptInterface")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        webView = WebView(this)
        setContentView(webView)

        webView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = true
        }

        webView.webChromeClient = WebChromeClient()
        webView.webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                return false
            }

            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)
                // 页面加载完成后配置上传接口
                setUploadConfig("https://your-domain.com/upload.php", "your-secret-token")
            }
        }

        // 注入原生 Bridge，前端可通过 window.Android 调用
        webView.addJavascriptInterface(EditorBridge(), "Android")

        // 加载本地 HuEditor.html（assets 目录下需放置该文件）
        webView.loadUrl("file:///android_asset/HuEditor.html")
    }

    /**
     * 调用编辑器 JS 方法
     */
    private fun callJS(method: String, arg: String = "") {
        val script = when {
            arg.isEmpty() -> "GlobalMD.$method();"
            else -> "GlobalMD.$method($arg);"
        }
        runOnUiThread {
            webView.evaluateJavascript(script, null)
        }
    }

    fun setContent(markdown: String) {
        // 对传入字符串做简单转义后作为 JS 模板字符串参数
        val safe = markdown.replace("\\", "\\\\").replace("`", "\\`").replace("$", "\\$")
        callJS("setContent", "`$safe`")
    }

    fun getContent(callback: (String) -> Unit) {
        webView.evaluateJavascript("GlobalMD.getContent();") { result ->
            callback(result?.trim('"')?.replace("\\n", "\n") ?: "")
        }
    }

    fun clear() = callJS("clear")

    fun setUploadConfig(apiUrl: String, authToken: String) {
        val url = apiUrl.replace("\\", "\\\\").replace("'", "\\'")
        val token = authToken.replace("\\", "\\\\").replace("'", "\\'")
        callJS("setUploadConfig", "'$url', '$token'")
    }

    /**
     * 原生桥接类：供前端调用
     */
    inner class EditorBridge {
        @JavascriptInterface
        fun onUploadSuccess(url: String, name: String) {
            runOnUiThread {
                // 此处可更新原生 UI，例如把图片/文件信息展示到列表
                println("上传成功：$name -> $url")
            }
        }

        @JavascriptInterface
        fun onTextChanged(content: String) {
            runOnUiThread {
                println("内容变化，当前长度：${content.length}")
            }
        }
    }
}
