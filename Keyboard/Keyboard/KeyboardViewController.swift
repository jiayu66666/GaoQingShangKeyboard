import UIKit
import SwiftUI

/// 键盘扩展入口。用 UIKit 承载 SwiftUI 的 KeyboardView。
/// 同时承担所有与 textDocumentProxy 的交互（读输入框、插入、退格）。
final class KeyboardViewController: UIInputViewController, ObservableObject {

    // MARK: - ObservableObject 状态
    @Published var inputText: String = "" {
        didSet { if inputText.count > 500 { inputText = String(inputText.prefix(500)) } }
    }
    @Published var candidates: [ReplyCandidate] = []
    @Published var statusMessage: String? = nil
    @Published var emojiMode = false

    private var hostingController: UIHostingController<KeyboardView>?

    override func viewDidLoad() {
        super.viewDidLoad()

        let view = KeyboardView(controller: self)
        let host = UIHostingController(rootView: view)
        hostingController = host
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: self.view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
        ])
        host.didMove(toParent: self)
    }

    // MARK: - 一键自动识别
    func runAutoRecognize() {
        // 优先取剪贴板，其次取输入框已有文字
        var source: String? = ClipboardReader.readText()
        if source == nil || source!.isEmpty {
            let proxyText = (textDocumentProxy.documentContextBeforeInput ?? "") +
                             (textDocumentProxy.documentContextAfterInput ?? "")
            source = proxyText.isEmpty ? nil : proxyText
        }

        guard let text = source, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusMessage = "没识别到内容：请先复制对方的话，或点“粘贴”"
            return
        }

        inputText = text
        let analysis = ToneClassifier.analyze(text)
        candidates = ReplyGenerator.generate(for: analysis, original: text)
        statusMessage = "已识别「\(analysis.primary.displayName)」，点候选一键插入"
    }

    // MARK: - 粘贴
    func pasteFromClipboard() {
        guard let text = ClipboardReader.readText(), !text.isEmpty else {
            statusMessage = "剪贴板里没有文字，或未开启“允许完全访问”"
            return
        }
        inputText = text
        statusMessage = nil
    }

    // MARK: - 插入候选
    func insert(candidate: ReplyCandidate) {
        // 先清掉输入框内用户敲的旧字，再插入候选（避免拼接混乱）
        while textDocumentProxy.hasText {
            textDocumentProxy.deleteBackward()
        }
        textDocumentProxy.insertText(candidate.text)
        candidates = []
        inputText = ""
        statusMessage = nil
        // 插入后收起键盘
        dismissKeyboard()
    }

    // MARK: - 退格 / 清空 / 发送
    func deleteBackward() {
        if inputText.isEmpty {
            textDocumentProxy.deleteBackward()
        } else {
            inputText.removeLast()
        }
    }

    func clearAll() {
        inputText = ""
        candidates = []
        while textDocumentProxy.hasText {
            textDocumentProxy.deleteBackward()
        }
    }

    func commitAndReturn() {
        // 把输入框里的内容提交给宿主，并换行（模拟发送）
        if !inputText.isEmpty {
            textDocumentProxy.insertText(inputText)
            inputText = ""
        }
        textDocumentProxy.insertText("\n")
        dismissKeyboard()
    }

    // MARK: - 切换 / 模式
    func toggleEmojiMode() {
        emojiMode.toggle()
        if emojiMode {
            // 切到系统 emoji 键盘（hostApp 键盘切换不可控，这里退回到下一键盘）
            switchToNextKeyboard()
        }
    }

    func switchToNextKeyboard() {
        advanceToNextInputMode()
    }
}
