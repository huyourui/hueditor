import UIKit
import WebKit

/**
 * HuEditor iOS Swift WKWebView 嵌入示例
 * 通过 WKWebView 加载单文件编辑器，并利用 WKScriptMessageHandler 实现双向通信。
 */
class ViewController: UIViewController {

    var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // 配置 WKWebView，注入原生桥接对象 "iosBridge"
        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "iosBridge")
        // 允许加载本地文件
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(webView)

        // 加载本地 HuEditor.html（已加入 Bundle）
        if let url = Bundle.main.url(forResource: "HuEditor", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }

        // 监听编辑器就绪消息（也可通过 evaluateJavaScript 主动调用）
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.setUploadConfig(apiUrl: "https://your-domain.com/upload.php", authToken: "your-secret-token")
        }
    }

    // MARK: - 调用编辑器 JS 方法

    func callJS(_ script: String) {
        webView.evaluateJavaScript(script) { _, error in
            if let error = error {
                print("JS 调用失败：\(error)")
            }
        }
    }

    func setContent(_ markdown: String) {
        // 对字符串做 JSON 编码，避免引号冲突
        guard let data = try? JSONSerialization.data(withJSONObject: markdown, options: []),
              let json = String(data: data, encoding: .utf8) else { return }
        callJS("GlobalMD.setContent(\(json));")
    }

    func getContent(completion: @escaping (String) -> Void) {
        webView.evaluateJavaScript("GlobalMD.getContent();") { result, error in
            if let text = result as? String {
                completion(text)
            } else {
                completion("")
            }
        }
    }

    func clear() {
        callJS("GlobalMD.clear();")
    }

    func setUploadConfig(apiUrl: String, authToken: String) {
        callJS("GlobalMD.setUploadConfig('\(apiUrl)', '\(authToken)');")
    }
}

// MARK: - WKScriptMessageHandler 接收前端消息
extension ViewController: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "iosBridge",
              let body = message.body as? [String: Any] else { return }

        let type = body["type"] as? String ?? ""
        switch type {
        case "HuEditorReady":
            print("HuEditor 已就绪，版本：\(body["version"] ?? "")")
        case "uploadSuccess":
            if let url = body["url"] as? String, let name = body["name"] as? String {
                print("上传成功：\(name) -> \(url)")
            }
        case "contentChanged":
            if let content = body["content"] as? String {
                print("内容变化，长度：\(content.count)")
            }
        default:
            break
        }
    }
}
