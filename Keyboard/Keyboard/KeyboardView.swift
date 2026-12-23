import SwiftUI
import UIKit

/// 键盘主界面（SwiftUI）。布局对齐参考图：
/// 顶部功能栏 → 输入框 + 粘贴 → 3x3 候选网格 + 右侧竖排功能键 → 分页点 → 底部切换/语音栏
struct KeyboardView: View {
    @ObservedObject var controller: KeyboardViewController

    // 主题色（淡紫）
    private let bgTop = Color(red: 0.92, green: 0.88, blue: 0.99)
    private let bgBottom = Color(red: 0.97, green: 0.95, blue: 1.0)
    private let accent = Color(red: 0.62, green: 0.46, blue: 0.95)   // 主紫
    private let accentSoft = Color(red: 0.82, green: 0.74, blue: 0.98)

    var body: some View {
        VStack(spacing: 8) {
            topBar
            inputRow
            gridAndSide
            pageDots
            bottomBar
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [bgTop, bgBottom],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    // MARK: - 顶部功能栏
    private var topBar: some View {
        HStack(spacing: 8) {
            // 左侧品牌圆标
            ZStack {
                Circle().fill(accent).frame(width: 30, height: 30)
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            // "帮你回" 主按钮
            Button(action: controller.runAutoRecognize) {
                Text("帮你回")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(accent))
            }
            // 标签
            Text("超会话 · 花式开场")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Spacer()
            // 表情 + 切换
            iconButton("face.smiling", action: { controller.toggleEmojiMode() })
            iconButton("arrow.left.arrow.right", action: { controller.switchToNextKeyboard() })
        }
    }

    // MARK: - 输入框 + 粘贴
    private var inputRow: some View {
        HStack(spacing: 8) {
            TextEditor(text: $controller.inputText)
                .font(.system(size: 15))
                .frame(height: 54)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 12).fill(Color.white)
                )
                .overlay(
                    Group {
                        if controller.inputText.isEmpty {
                            Text("+ 请粘贴 TA 的话")
                                .font(.system(size: 15))
                                .foregroundColor(Color(red: 0.7, green: 0.8, blue: 0.95))
                                .padding(.leading, 12)
                                .allowsHitTesting(false)
                        }
                    },
                    alignment: .topLeading
                )
            // 粘贴按钮
            Button(action: controller.pasteFromClipboard) {
                Text("粘贴")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(accent))
            }
        }
    }

    // MARK: - 3x3 网格 + 右侧竖排
    private var gridAndSide: some View {
        HStack(spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                      spacing: 8) {
                ForEach(controller.candidates) { c in
                    candidateCell(c)
                }
                // 不足 9 个用占位卡片补齐，保持网格稳定
                if controller.candidates.count < 9 {
                    ForEach(0..<(9 - controller.candidates.count), id: \.self) { _ in
                        placeholderCell
                    }
                }
            }
            .frame(maxWidth: .infinity)

            // 右侧竖排功能键
            VStack(spacing: 8) {
                sideButton("退格", system: "delete.left", action: controller.deleteBackward)
                sideButton("清空", system: "trash", action: controller.clearAll)
                // 发送（浅紫底）
                Button(action: controller.commitAndReturn) {
                    Text("发送")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(RoundedRectangle(cornerRadius: 10).fill(accentSoft))
                }
            }
            .frame(width: 60)
        }
    }

    private func candidateCell(_ c: ReplyCandidate) -> some View {
        Button(action: { controller.insert(candidate: c) }) {
            VStack(spacing: 3) {
                Text(c.tone.emoji)
                    .font(.system(size: 20))
                Text(c.text)
                    .font(.system(size: 11))
                    .foregroundColor(.primary)
                    .lineLimit(3)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .frame(maxWidth: .infinity, minHeight: 78)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
            )
        }
    }

    private var placeholderCell: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.white.opacity(0.4))
            .frame(maxWidth: .infinity, minHeight: 78)
    }

    private func sideButton(_ label: String, system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: system).font(.system(size: 16))
                Text(label).font(.system(size: 11))
            }
            .foregroundColor(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.85)))
        }
    }

    private func iconButton(_ system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle().fill(accent).frame(width: 30, height: 30)
                Image(systemName: system)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - 分页点
    private var pageDots: some View {
        HStack(spacing: 5) {
            Circle().fill(accent).frame(width: 6, height: 6)
            Circle().fill(Color.gray.opacity(0.35)).frame(width: 6, height: 6)
        }
    }

    // MARK: - 底部栏
    private var bottomBar: some View {
        HStack {
            Button(action: controller.switchToNextKeyboard) {
                Image(systemName: "globe")
                    .font(.system(size: 18))
                    .foregroundColor(.secondary)
                    .frame(width: 40, height: 30)
            }
            Spacer()
            Button(action: { /* 语音输入：宿主能力，扩展内仅占位 */ }) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.secondary)
                    .frame(width: 40, height: 30)
            }
        }
    }
}
