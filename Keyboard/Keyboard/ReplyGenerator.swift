import Foundation

/// 候选生成器：根据识别出的语气，从模板库生成自然、得体、不生硬的回复。
/// 模板设计原则：口语化、留有余地、不用套话空话。
struct ReplyGenerator {

    static func generate(for analysis: ToneAnalysis, original: String) -> [ReplyCandidate] {
        // 提取对方名字/称呼（简单启发式：常见称呼词）
        let name = extractName(from: original)

        let pool: [ToneCategory: [(String, String)]] = [
            .praise: [
                ("你这波操作我是真服气的，给我看愣了都", "夸"),
                ("\(name)你就是我见过最会整活的人，没有之一", "夸"),
                ("真的假的，这也太顶了吧，我直接喊牛", "夸"),
                ("还得是你，换我早搞不定了", "夸"),
                ("你认真起来的样子，帅得有点犯规了", "夸"),
            ],
            .ambiguous: [
                ("刚还在想你呢，你就出现了，是不是有默契", "撩"),
                ("你这句话，我看了三遍，越看越上头", "撩"),
                ("跟你聊天总让我走神，怪你", "撩"),
                ("所以你现在，是不是也在想我", "撩"),
                ("别总这么会说话，我会当真的哦", "撩"),
            ],
            .comfort: [
                ("辛苦了，扛了这么多还惦记着我，抱抱", "暖"),
                ("没事的，我在呢，你慢慢说，我听着", "暖"),
                ("你已经做得很好了，别给自己那么大压力", "暖"),
                ("累了就歇会儿，剩下的我陪你一起扛", "暖"),
                ("换谁都难受，你已经很坚强了，真的", "暖"),
            ],
            .cold: [
                ("嗯，你说得有道理，我听着呢", "冷"),
                ("行，知道了", "冷"),
                ("这事我知道了，回头再说吧", "冷"),
            ],
            .cute: [
                ("好呀好呀，你说了算嘛~", "软"),
                ("人家都听你的啦，不许欺负我哦", "软"),
                ("嘿嘿，被你这么说我都不好意思啦", "软"),
                ("好嘛好嘛，你最好了~", "软"),
            ],
            .roast: [
                ("就你嘴贫，不过我还挺吃这套的", "怼"),
                ("行行行你厉害，我认输还不行吗", "怼"),
                ("你也就敢在我这横，换别人早跑了", "怼"),
                ("这话说的，我竟一时分不清你是在夸我还是损我", "怼"),
            ],
            .sober: [
                ("这事我给你捋捋：先把情绪放一边，单看利弊", "清醒"),
                ("别急着决定，缓两天再看看，往往答案自己就出来了", "清醒"),
                ("说实话，值不值得你心里其实有数，就是不甘心", "清醒"),
                ("先把自己过明白，别的都会慢慢有答案", "清醒"),
            ],
            .help: [
                ("没问题，包我身上，你说个时间", "帮"),
                ("这个我熟，我带你过一遍，很快", "帮"),
                ("行，我记下了，弄好了第一时间告诉你", "帮"),
            ],
            .apology: [
                ("别这么说，谁还没个疏忽的时候，没事的", "解"),
                ("我没往心里去，你别有负担", "解"),
                ("好啦，翻篇，我们还是好朋友", "解"),
            ],
            .question: [
                ("这个我回头细说，一两句讲不清，但你问对了人", "答"),
                ("好问题，让我想想怎么跟你说清楚", "答"),
                ("简单说就是：\(name)你听我慢慢讲", "答"),
            ],
            .neutral: [
                ("你说的我懂了，我也正想这么回你", "通"),
                ("哈哈，跟你说话就是舒服", "通"),
                ("收到，我觉得挺有道理的", "通"),
            ],
        ]

        // 按语气取主模板，不足时用 neutral 补齐
        var candidates: [ReplyCandidate] = []
        let primaryPool = pool[analysis.primary] ?? pool[.neutral]!
        let neutralPool = pool[.neutral]!

        for (i, item) in primaryPool.enumerated() {
            candidates.append(ReplyCandidate(text: item.0, tone: analysis.primary, styleTag: item.1))
            _ = i
        }
        if candidates.count < 6 {
            for item in neutralPool where candidates.count < 6 {
                candidates.append(ReplyCandidate(text: item.0, tone: .neutral, styleTag: item.1))
            }
        }

        return Array(candidates.prefix(9))
    }

    private static func extractName(from text: String) -> String {
        // 常见称呼；未命中返回 "你"
        let names = ["宝贝", "亲爱的", "宝宝", "姐妹", "兄弟", "姐", "哥", "朋友"]
        for n in names where text.contains(n) {
            return n
        }
        return "你"
    }
}
