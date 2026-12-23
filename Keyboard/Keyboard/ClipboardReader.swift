import UIKit

/// 剪贴板读取。仅当开启"允许完全访问"（RequestsOpenAccess = YES）后有效。
/// 未开启完全访问时，UIPasteboard 可能拿不到内容，返回 nil。
enum ClipboardReader {

    static func readText() -> String? {
        // 键盘扩展内读取剪贴板需要完全访问权限
        guard UIPasteboard.general.hasStrings else { return nil }
        return UIPasteboard.general.string?
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func hasText() -> Bool {
        UIPasteboard.general.hasStrings
    }
}
