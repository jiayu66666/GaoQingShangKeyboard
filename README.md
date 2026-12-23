# 高情商回复键盘（iOS 自定义键盘）

参考"帮你回"风格的聊天辅助输入法。用户复制对方的话，键盘一键识别语气场景，生成高情商回复候选，一键插入输入框。

## 实现范围

- iOS 16+，SwiftUI 实现键盘 UI（可回落 UIKit），自定义键盘扩展（Custom Keyboard Extension）
- 纯本地规则生成（内置语气识别 + 模板库），无需联网即可出候选；预留 LLM 接口位
- 一键识别 = 读剪贴板 + 读当前输入框文本，两条通道取最新内容
- 一键插入 = `textDocumentProxy.insertText(_:)`

## 硬性约束（iOS 键盘扩展的边界）

1. 键盘**读不到聊天记录上下文**，只能读当前输入框文本 + 剪贴板（需 RequestsOpenAccess）
2. 一键识别的内容来源只能是：a) 用户粘贴到剪贴板的话 b) 输入框里已敲的文字
3. 拿到候选后，插入输入框必须由用户点击候选触发（`insertText`），不能静默写
4. 表情、麦克风、发送等按钮：麦克风/发送是宿主 App 能力，键盘内无法直接驱动发送

## 权限

- `RequestsOpenAccess`（= YES）：开启剪贴板读取能力。必须在 Info.plist 显式声明并在系统设置手动授权
- 网络访问（可选，仅 LLM 模式需要）：`NSAppTransportSecurity` 允许 HTTPS

## 目录

```
GaoQingShangKeyboard/
├── Keyboard/                  # 键盘扩展 target
│   ├── Keyboard/
│   │   ├── KeyboardViewController.swift   # 入口（UIKit 承载 SwiftUI）
│   │   ├── KeyboardView.swift             # 键盘主界面
│   │   ├── ToneClassifier.swift           # 语气/场景识别（本地）
│   │   ├── ReplyGenerator.swift           # 候选生成（模板库）
│   │   ├── ClipboardReader.swift          # 剪贴板读取
│   │   └── Info.plist
│   └── Assets.xcassets
├── Shared/                    # 共享逻辑（主 App 与键盘复用）
│   └── ReplyModels.swift
├── GaoQingShang.xcodeproj/    # 工程（含主 App + 键盘扩展两个 target）
└── README.md
```

## 构建与安装

本机为 Windows，无法本地编译 IPA。任选其一：

1. **macOS + Xcode**：`open GaoQingShang.xcodeproj`，选真机，Product > Run
2. **GitHub Actions 免费 macOS runner**：见仓库内 `.github/workflows/build.yml`，push 后自动出 IPA

装到手机（自用）：
- 免费 Apple ID：Sideloadly / AltStore 侧载，7 天重签，最多 3 个 App
- 付费开发者账号（$99/年）：签名 1 年，免每周重签
- 安装后到 设置 > 通用 > 键盘 > 键盘 > 添加新键盘，勾选本键盘，再点进去打开"允许完全访问"

## 一键交互流程

1. 用户复制对方的话（或已在输入框敲字）
2. 点"粘贴"按钮 → 从剪贴板读入输入框预览区
3. 点一键识别（🌟 或顶部"帮你回"）→ 本地分析语气/场景 → 网格刷出 6~9 条候选
4. 点任意候选 → `insertText` 插入宿主输入框 → 键盘自动降下
