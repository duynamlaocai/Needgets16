import Foundation

public struct FengShuiDailyInfo {
    public let userElement: String      // Kim / Mộc / Thủy / Hỏa / Thổ
    public let userZodiac: String       // Tý..Hợi
    public let userZodiacEmoji: String
    public let compatibilityLabel: String // Tam hợp / Lục hợp / Bình hòa / Tương hại / Xung tuổi
    public let luckyColors: [String]
    public let lifePathNumber: Int
    public let numerologyTitle: String
    public let starSignVi: String
    public let angelNumber: String
}

public struct VocabWord: Identifiable, Hashable {
    public let id: String
    public let word: String
    public let phonetic: String
    public let meaningVi: String
}

public enum FengShuiEngine {
    public static func analyze(birthDate: Date, on date: Date = Date()) -> FengShuiDailyInfo {
        let cal = Calendar.current
        let bYear = cal.component(.year, from: birthDate)
        let bMonth = cal.component(.month, from: birthDate)
        let bDay = cal.component(.day, from: birthDate)

        // Bản mệnh Ngũ Hành (Can + Chi)
        let canIdx = ((bYear + 6) % 10 + 10) % 10
        let chiIdx = ((bYear + 8) % 12 + 12) % 12
        let canVal = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5][canIdx]
        let chiVal = [0, 0, 1, 1, 2, 2, 0, 0, 1, 1, 2, 2][chiIdx]
        var sum = canVal + chiVal
        if sum > 5 { sum -= 5 }
        let userElement = ["Kim", "Thủy", "Hỏa", "Thổ", "Mộc"][(sum - 1) % 5]
        let userZodiac = LunarCalendarEngine.animals[chiIdx]
        let userEmoji = LunarCalendarEngine.animalEmojis[chiIdx]

        // Quan hệ giữa tuổi người dùng và Địa Chi ngày hôm nay
        let lunarToday = LunarCalendarEngine.convertSolarToLunar(date)
        let todayChi = ((lunarToday.julianDay + 1) % 12 + 12) % 12
        let compat = chiCompatibility(userChi: chiIdx, dayChi: todayChi)

        // Màu may mắn theo Bản Mệnh (tương sinh + bản mệnh)
        let luckyColors: [String] = {
            switch userElement {
            case "Kim": return ["Trắng", "Vàng kim", "Nâu đất"]
            case "Mộc": return ["Xanh lá", "Xanh dương", "Đen"]
            case "Thủy": return ["Xanh dương", "Đen", "Trắng"]
            case "Hỏa": return ["Đỏ", "Cam", "Xanh lá"]
            default: return ["Vàng", "Nâu", "Đỏ hồng"]
            }
        }()

        // Thần số học (Life Path)
        let lp = lifePath(day: bDay, month: bMonth, year: bYear)
        let numTitle = numerologyMeaning(lp)

        // Cung Hoàng Đạo
        let star = starSign(day: bDay, month: bMonth)

        // Số thiên thần theo ngày
        let angelPool = ["111 · Khởi đầu mới", "222 · Cân bằng hài hòa", "333 · Sáng tạo thăng hoa", "444 · Vững chãi bảo hộ", "555 · Chuyển mình bứt phá", "777 · Trực giác dẫn lối", "888 · Tài lộc dồi dào", "999 · Tròn đầy viên mãn"]
        let angel = angelPool[abs(lunarToday.julianDay) % angelPool.count]

        return FengShuiDailyInfo(
            userElement: userElement,
            userZodiac: userZodiac,
            userZodiacEmoji: userEmoji,
            compatibilityLabel: compat,
            luckyColors: luckyColors,
            lifePathNumber: lp,
            numerologyTitle: numTitle,
            starSignVi: star,
            angelNumber: angel
        )
    }

    private static func chiCompatibility(userChi: Int, dayChi: Int) -> String {
        if userChi == dayChi { return "Ngày tuổi của bạn" }
        if (userChi + 6) % 12 == dayChi { return "Xung tuổi" }
        // Tam hợp: (0,4,8), (1,5,9), (2,6,10), (3,7,11)
        if userChi % 4 == dayChi % 4 { return "Tam hợp" }
        // Lục hợp pairs
        let lucHop: Set<Set<Int>> = [[0,1],[2,11],[3,10],[4,9],[5,8],[6,7]]
        if lucHop.contains([userChi, dayChi]) { return "Lục hợp" }
        // Tương hại pairs
        let tuongHai: Set<Set<Int>> = [[0,7],[1,6],[2,5],[3,4],[8,11],[9,10]]
        if tuongHai.contains([userChi, dayChi]) { return "Tương hại" }
        return "Bình hòa"
    }

    private static func lifePath(day: Int, month: Int, year: Int) -> Int {
        func reduce(_ n: Int) -> Int {
            var v = n
            while v > 9 && v != 11 && v != 22 && v != 33 {
                v = String(v).compactMap { $0.wholeNumberValue }.reduce(0, +)
            }
            return v
        }
        return reduce(reduce(day) + reduce(month) + reduce(year))
    }

    private static func numerologyMeaning(_ n: Int) -> String {
        switch n {
        case 1: return "Khởi đầu & Tiên phong"
        case 2: return "Hòa hợp & Kết nối"
        case 3: return "Sáng tạo & Lan tỏa"
        case 4: return "Kỷ luật & Vững bền"
        case 5: return "Linh hoạt & Tự do"
        case 6: return "Yêu thương & Chăm sóc"
        case 7: return "Trực giác & Chiêm nghiệm"
        case 8: return "Tài lộc & Điều hành"
        case 9: return "Nhân ái & Viên mãn"
        case 11: return "Trực giác bậc thầy"
        case 22: return "Kiến tạo bậc thầy"
        case 33: return "Chữa lành bậc thầy"
        default: return "Cân bằng"
        }
    }

    private static func starSign(day: Int, month: Int) -> String {
        switch (month, day) {
        case (1, 20...31), (2, 1...18): return "Bảo Bình ♒︎"
        case (2, 19...29), (3, 1...20): return "Song Ngư ♓︎"
        case (3, 21...31), (4, 1...19): return "Bạch Dương ♈︎"
        case (4, 20...30), (5, 1...20): return "Kim Ngưu ♉︎"
        case (5, 21...31), (6, 1...20): return "Song Tử ♊︎"
        case (6, 21...30), (7, 1...22): return "Cự Giải ♋︎"
        case (7, 23...31), (8, 1...22): return "Sư Tử ♌︎"
        case (8, 23...31), (9, 1...22): return "Xử Nữ ♍︎"
        case (9, 23...30), (10, 1...22): return "Thiên Bình ♎︎"
        case (10, 23...31), (11, 1...21): return "Bọ Cạp ♏︎"
        case (11, 22...30), (12, 1...21): return "Nhân Mã ♐︎"
        default: return "Ma Kết ♑︎"
        }
    }

    public static let vocabDeck: [VocabWord] = [
        VocabWord(id: "1", word: "Serendipity", phonetic: "/ˌser.ənˈdɪp.ə.ti/", meaningVi: "Sự tình cờ may mắn"),
        VocabWord(id: "2", word: "Resilience", phonetic: "/rɪˈzɪl.jəns/", meaningVi: "Khả năng phục hồi bền bỉ"),
        VocabWord(id: "3", word: "Ephemeral", phonetic: "/ɪˈfem.ər.əl/", meaningVi: "Phù du, ngắn ngủi"),
        VocabWord(id: "4", word: "Luminous", phonetic: "/ˈluː.mɪ.nəs/", meaningVi: "Sáng rực rỡ, tỏa sáng"),
        VocabWord(id: "5", word: "Equanimity", phonetic: "/ˌek.wəˈnɪm.ə.ti/", meaningVi: "Sự bình thản trong tâm"),
        VocabWord(id: "6", word: "Solitude", phonetic: "/ˈsɒl.ɪ.tjuːd/", meaningVi: "Sự tĩnh lặng một mình"),
        VocabWord(id: "7", word: "Gratitude", phonetic: "/ˈɡræt.ɪ.tjuːd/", meaningVi: "Lòng biết ơn"),
        VocabWord(id: "8", word: "Momentum", phonetic: "/məˈmen.təm/", meaningVi: "Đà tiến, động lực"),
        VocabWord(id: "9", word: "Clarity", phonetic: "/ˈklær.ə.ti/", meaningVi: "Sự sáng tỏ, rõ ràng"),
        VocabWord(id: "10", word: "Persevere", phonetic: "/ˌpɜː.sɪˈvɪər/", meaningVi: "Kiên trì bền bỉ"),
        VocabWord(id: "11", word: "Sonder", phonetic: "/ˈsɒn.dər/", meaningVi: "Nhận ra mỗi người đều có cuộc đời sâu sắc"),
        VocabWord(id: "12", word: "Vellichor", phonetic: "/ˈvel.ɪ.kɔːr/", meaningVi: "Cảm giác hoài niệm ở hiệu sách cũ"),
        VocabWord(id: "13", word: "Petrichor", phonetic: "/ˈpet.rɪ.kɔːr/", meaningVi: "Mùi đất sau cơn mưa"),
        VocabWord(id: "14", word: "Halcyon", phonetic: "/ˈhæl.si.ən/", meaningVi: "Êm đềm, thanh bình"),
        VocabWord(id: "15", word: "Flourish", phonetic: "/ˈflʌr.ɪʃ/", meaningVi: "Phát triển rực rỡ"),
        VocabWord(id: "16", word: "Catalyst", phonetic: "/ˈkæt.əl.ɪst/", meaningVi: "Chất xúc tác tạo thay đổi"),
        VocabWord(id: "17", word: "Mindful", phonetic: "/ˈmaɪnd.fəl/", meaningVi: "Chánh niệm, tỉnh thức"),
        VocabWord(id: "18", word: "Harmony", phonetic: "/ˈhɑː.mə.ni/", meaningVi: "Sự hài hòa, đồng điệu")
    ]

    public static func wordOfTheDay(for date: Date = Date()) -> VocabWord {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return vocabDeck[day % vocabDeck.count]
    }
}
