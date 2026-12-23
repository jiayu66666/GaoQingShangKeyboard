import Foundation

/// 语气 / 场景分类
enum ToneCategory: String, CaseIterable, Codable {
    case praise        // 夸赞对方
    case ambiguous     // 暧昧/撩
    case comfort       // 安慰/善解人意
    case cold          // 高冷
    case cute          // 软萌/萝莉
    case roast         // 怼一下/调侃
    case sober         // 人间清醒/理性
    case help          // 求助/请求
    case apology       // 道歉
    case question      // 一般问答
    case neutral       // 兜底

    var displayName: String {
        switch self {
        case .praise:    return "高情商"
        case .ambiguous: return "暧昧"
        case .comfort:   return "善解人意"
        case .cold:      return "高冷御姐"
        case .cute:      return "萝莉软妹"
        case .roast:     return "怼一下"
        case .sober:     return "人间清醒"
        case .help:      return "求助"
        case .apology:   return "道歉"
        case .question:  return "问答"
        case .neutral:   return "通用"
        }
    }

    var emoji: String {
        switch self {
        case .praise:    return "🌟"
        case .ambiguous: return "💋"
        case .comfort:   return "🌱"
        case .cold:      return "👠"
        case .cute:      return "🎀"
        case .roast:     return "💥"
        case .sober:     return "📖"
        case .help:      return "🙏"
        case .apology:   return "🥺"
        case .question:  return "💬"
        case .neutral:   return "✨"
        }
    }
}

/// 一条回复候选
struct ReplyCandidate: Identifiable, Codable {
    let id: UUID
    let text: String
    let tone: ToneCategory
    let styleTag: String   // 如 "撩" / "夸" / "怼"

    init(text: String, tone: ToneCategory, styleTag: String) {
        self.id = UUID()
        self.text = text
        self.tone = tone
        self.styleTag = styleTag
    }
}

/// 识别结果
struct ToneAnalysis {
    let primary: ToneCategory
    let scores: [ToneCategory: Double]
    let keywords: [String]
}
