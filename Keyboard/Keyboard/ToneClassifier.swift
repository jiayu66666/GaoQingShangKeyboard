import Foundation

/// 本地语气 / 场景识别器。
/// 用关键词 + 规则打分，无需联网。够用即止，避免引入外部依赖。
struct ToneClassifier {

    /// 每个分类对应的关键词（含否定前缀会单独处理）
    private static let keywordTable: [ToneCategory: [String]] = [
        .praise:    ["厉害", "牛", "强", "优秀", "棒", "佩服", "大佬", "大神", "恭喜", "好看", "帅", "美"],
        .ambiguous: ["想你", "喜欢", "爱", "宝贝", "亲爱的", "抱", "亲", "睡了吗", "在干嘛", "约会", "约"],
        .comfort:   ["难过", "累", "烦", "压力", "委屈", "哭", "难受", "不开心", "低落", "焦虑", "失眠", "生病"],
        .cold:      ["随便", "哦", "嗯", "呵呵", "好吧", "无所谓"],
        .cute:      ["呀", "啦", "嘛", "哦", "嘻嘻", "嘿嘿", "么么", "可爱", "乖乖"],
        .roast:     ["傻", "笨", "猪", "欠", "讨厌", "滚", "损", "欺负", "气死"],
        .sober:     ["分手", "复合", "值不值", "怎么办", "要不要", "该不该", "纠结", "现实", "工作", "钱", "房子"],
        .help:      ["帮", "麻烦", "请教", "借", "带一下", "求", "能不能", "可以吗"],
        .apology:   ["对不起", "抱歉", "不好意思", "我错了", "原谅"],
        .question:  ["？", "?", "吗", "呢", "多少", "哪里", "怎么", "为什么", "什么"],
        .neutral:   []
    ]

    /// 疑问句判定（末尾标点 + 疑问词）
    private static func isQuestion(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasSuffix("？") || trimmed.hasSuffix("?") { return true }
        let qWords = ["吗", "呢", "多少", "哪里", "怎么", "为什么", "什么", "是不是", "有没有"]
        return qWords.contains { trimmed.contains($0) }
    }

    static func analyze(_ text: String) -> ToneAnalysis {
        let lower = text.lowercased()
        var scores: [ToneCategory: Double] = [:]
        var hitKeywords: [String] = []

        for (tone, words) in keywordTable where tone != .neutral {
            var score: Double = 0
            for w in words {
                if lower.contains(w) {
                    score += 1.0
                    if hitKeywords.count < 6 { hitKeywords.append(w) }
                }
            }
            if score > 0 { scores[tone] = score }
        }

        // 疑问优先
        if isQuestion(text) {
            scores[.question, default: 0] += 2.0
        }

        // 无命中 → neutral
        var primary: ToneCategory = .neutral
        if let best = scores.max(by: { $0.value < $1.value }), best.value > 0 {
            primary = best.key
        } else {
            scores[.neutral] = 1.0
        }

        return ToneAnalysis(primary: primary, scores: scores, keywords: hitKeywords)
    }
}
