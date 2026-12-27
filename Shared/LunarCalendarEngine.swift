import Foundation

/// Exact Vietnamese Lunar Calendar (Âm lịch Việt Nam, UTC+7) based on Hồ Ngọc Đức's astronomical algorithm,
/// plus Can Chi, Giờ Hoàng Đạo, Ngày Hoàng Đạo, Ngũ Hành, 24 Tiết Khí, Moon Phase, and Daylight calculator.
public struct LunarDateInfo: Equatable, Hashable {
    public let day: Int
    public let month: Int
    public let year: Int
    public let isLeapMonth: Bool
    public let julianDay: Int

    public var shortString: String {
        let m = isLeapMonth ? "\(month)N" : "\(month)"
        return "\(day)/\(m)"
    }

    public var fullString: String {
        let leap = isLeapMonth ? " (Nhuận)" : ""
        return "Ngày \(day) tháng \(month)\(leap) năm \(yearCanChi)"
    }

    public var dayDisplay: String {
        day == 1 ? "\(day)/\(month)" : "\(day)"
    }

    public var yearCanChi: String {
        LunarCalendarEngine.yearCanChi(year: year)
    }

    public var monthCanChi: String {
        LunarCalendarEngine.monthCanChi(lunarMonth: month, lunarYear: year)
    }

    public var dayCanChi: String {
        LunarCalendarEngine.dayCanChi(jd: julianDay)
    }

    public var dayElement: String {
        LunarCalendarEngine.dayElement(jd: julianDay)
    }

    public var zodiacAnimal: String {
        LunarCalendarEngine.zodiacAnimal(year: year)
    }

    public var zodiacEmoji: String {
        LunarCalendarEngine.zodiacEmoji(year: year)
    }

    public var luckyHours: [String] {
        LunarCalendarEngine.luckyHours(jd: julianDay)
    }

    public var luckyHoursCompact: String {
        luckyHours.joined(separator: " · ")
    }

    public var isHoangDaoDay: Bool {
        LunarCalendarEngine.isHoangDaoDay(lunarMonth: month, jd: julianDay)
    }

    public var solarTerm: String {
        LunarCalendarEngine.solarTerm(jd: julianDay)
    }

    public var isVegetarianDay: Bool {
        [1, 14, 15, 30].contains(day)
    }

    public var vietnameseHoliday: String? {
        LunarCalendarEngine.lunarHoliday(day: day, month: month)
    }
}

public struct MoonPhaseInfo {
    public let illuminationPercent: Int
    public let phaseNameVi: String
    public let sfSymbol: String
    public let daysToFullMoon: Int
    public let ageDays: Double
}

public struct DaylightInfo {
    public let sunrise: Date
    public let sunset: Date
    public let progress: Double
    public let isDaytime: Bool
    public let daylightMinutes: Int
}

public enum LunarCalendarEngine {
    public static let can = ["Giáp", "Ất", "Bính", "Đinh", "Mậu", "Kỷ", "Canh", "Tân", "Nhâm", "Quý"]
    public static let chi = ["Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"]
    public static let chiHours = [
        "Tý (23-1h)", "Sửu (1-3h)", "Dần (3-5h)", "Mão (5-7h)",
        "Thìn (7-9h)", "Tỵ (9-11h)", "Ngọ (11-13h)", "Mùi (13-15h)",
        "Thân (15-17h)", "Dậu (17-19h)", "Tuất (19-21h)", "Hợi (21-23h)"
    ]
    public static let chiHoursShort = [
        "Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ",
        "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"
    ]
    public static let animals = ["Chuột", "Trâu", "Hổ", "Mèo", "Rồng", "Rắn", "Ngựa", "Dê", "Khỉ", "Gà", "Chó", "Heo"]
    public static let animalEmojis = ["🐭", "🐮", "🐯", "🐱", "🐲", "🐍", "🐴", "🐐", "🐵", "🐔", "🐶", "🐷"]
    public static let elements = ["Kim", "Thủy", "Hỏa", "Thổ", "Mộc"]

    public static let solarTerms = [
        "Xuân phân", "Thanh minh", "Cốc vũ", "Lập hạ", "Tiểu mãn", "Mang chủng",
        "Hạ chí", "Tiểu thử", "Đại thử", "Lập thu", "Xử thử", "Bạch lộ",
        "Thu phân", "Hàn lộ", "Sương giáng", "Lập đông", "Tiểu tuyết", "Đại tuyết",
        "Đông chí", "Tiểu hàn", "Đại hàn", "Lập xuân", "Vũ thủy", "Kinh trập"
    ]

    public static func jdFromDate(day: Int, month: Int, year: Int) -> Int {
        let a = (14 - month) / 12
        let y = year + 4800 - a
        let m = month + 12 * a - 3
        var jd = day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045
        if jd < 2299161 {
            jd = day + (153 * m + 2) / 5 + 365 * y + y / 4 - 32083
        }
        return jd
    }

    private static func newMoon(_ k: Int) -> Double {
        let kd = Double(k)
        let T = kd / 1236.85
        let T2 = T * T
        let T3 = T2 * T
        let dr = Double.pi / 180.0
        var jd1 = 2415020.75933 + 29.53058868 * kd + 0.0001178 * T2 - 0.000000155 * T3
        jd1 += 0.00033 * sin((166.56 + 132.87 * T - 0.009173 * T2) * dr)
        let M = 359.2242 + 29.10535608 * kd - 0.0000333 * T2 - 0.00000347 * T3
        let Mpr = 306.0253 + 385.81691806 * kd + 0.0107306 * T2 + 0.00001236 * T3
        let F = 21.2964 + 390.67050646 * kd - 0.0016528 * T2 - 0.00000239 * T3
        var C1 = (0.1734 - 0.000393 * T) * sin(M * dr) + 0.0021 * sin(2 * dr * M)
        C1 -= 0.4068 * sin(Mpr * dr) + 0.0161 * sin(dr * 2 * Mpr)
        C1 -= 0.0004 * sin(dr * 3 * Mpr)
        C1 += 0.0104 * sin(dr * 2 * F) - 0.0051 * sin(dr * (M + Mpr))
        C1 -= 0.0074 * sin(dr * (M - Mpr)) + 0.0004 * sin(dr * (2 * F + M))
        C1 -= 0.0004 * sin(dr * (2 * F - M)) - 0.0006 * sin(dr * (2 * F + Mpr))
        C1 += 0.0010 * sin(dr * (2 * F - Mpr)) + 0.0005 * sin(dr * (2 * Mpr + M))
        let deltat: Double
        if T < -11 {
            deltat = 0.001 + 0.000839 * T + 0.0002261 * T2 - 0.00000845 * T3 - 0.000000081 * T * T3
        } else {
            deltat = -0.000278 + 0.000265 * T + 0.000262 * T2
        }
        return jd1 + C1 - deltat
    }

    private static func sunLongitude(_ jdn: Double) -> Double {
        let T = (jdn - 2451545.0) / 36525.0
        let T2 = T * T
        let dr = Double.pi / 180.0
        let M = 357.52910 + 35999.05030 * T - 0.0001559 * T2 - 0.00000048 * T * T2
        let L0 = 280.46645 + 36000.76983 * T + 0.0003032 * T2
        var DL = (1.914600 - 0.004817 * T - 0.000014 * T2) * sin(dr * M)
        DL += (0.019993 - 0.000101 * T) * sin(dr * 2 * M) + 0.000290 * sin(dr * 3 * M)
        var L = (L0 + DL) * dr
        L -= Double.pi * 2.0 * floor(L / (Double.pi * 2.0))
        return L
    }

    private static func getNewMoonDay(_ k: Int, timeZone: Double = 7.0) -> Int {
        Int(floor(newMoon(k) + 0.5 + timeZone / 24.0))
    }

    private static func getSunLongitudeSector(_ dayNumber: Int, timeZone: Double = 7.0) -> Int {
        Int(floor(sunLongitude(Double(dayNumber) - 0.5 - timeZone / 24.0) / Double.pi * 6.0))
    }

    private static func getLunarMonth11(_ yy: Int, timeZone: Double = 7.0) -> Int {
        let off = Double(jdFromDate(day: 31, month: 12, year: yy) - 2415021)
        let k = Int(floor(off / 29.530588853))
        var nm = getNewMoonDay(k, timeZone: timeZone)
        let sunLong = getSunLongitudeSector(nm, timeZone: timeZone)
        if sunLong >= 9 {
            nm = getNewMoonDay(k - 1, timeZone: timeZone)
        }
        return nm
    }

    private static func getLeapMonthOffset(_ a11: Int, timeZone: Double = 7.0) -> Int {
        let k = Int(floor((Double(a11) - 2415021.076998695) / 29.530588853 + 0.5))
        var last = 0
        var i = 1
        var arc = getSunLongitudeSector(getNewMoonDay(k + i, timeZone: timeZone), timeZone: timeZone)
        repeat {
            last = arc
            i += 1
            arc = getSunLongitudeSector(getNewMoonDay(k + i, timeZone: timeZone), timeZone: timeZone)
        } while arc != last && i < 14
        return i - 1
    }

    public static func convertSolarToLunar(_ date: Date, timeZone: Double = 7.0) -> LunarDateInfo {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: Int(timeZone * 3600)) ?? .current
        let comps = cal.dateComponents([.day, .month, .year], from: date)
        return convertSolarToLunar(
            day: comps.day ?? 1,
            month: comps.month ?? 1,
            year: comps.year ?? 2026,
            timeZone: timeZone
        )
    }

    public static func convertSolarToLunar(day: Int, month: Int, year: Int, timeZone: Double = 7.0) -> LunarDateInfo {
        let dayNumber = jdFromDate(day: day, month: month, year: year)
        let k = Int(floor((Double(dayNumber) - 2415021.076998695) / 29.530588853))
        var monthStart = getNewMoonDay(k + 1, timeZone: timeZone)
        if monthStart > dayNumber {
            monthStart = getNewMoonDay(k, timeZone: timeZone)
        }
        var a11 = getLunarMonth11(year, timeZone: timeZone)
        var b11 = a11
        var lunarYear: Int
        if a11 >= monthStart {
            lunarYear = year
            a11 = getLunarMonth11(year - 1, timeZone: timeZone)
        } else {
            lunarYear = year + 1
            b11 = getLunarMonth11(year + 1, timeZone: timeZone)
        }
        let lunarDay = dayNumber - monthStart + 1
        let diff = Int(floor(Double(monthStart - a11) / 29.0))
        var lunarLeap = false
        var lunarMonth = diff + 11
        if b11 - a11 > 365 {
            let leapMonthDiff = getLeapMonthOffset(a11, timeZone: timeZone)
            if diff >= leapMonthDiff {
                lunarMonth = diff + 10
                if diff == leapMonthDiff {
                    lunarLeap = true
                }
            }
        }
        if lunarMonth > 12 {
            lunarMonth -= 12
        }
        if lunarMonth >= 11 && diff < 4 {
            lunarYear -= 1
        }
        return LunarDateInfo(day: lunarDay, month: lunarMonth, year: lunarYear, isLeapMonth: lunarLeap, julianDay: dayNumber)
    }

    public static func yearCanChi(year: Int) -> String {
        let c = (year + 6) % 10
        let ch = (year + 8) % 12
        return "\(can[(c + 10) % 10]) \(chi[(ch + 12) % 12])"
    }

    public static func monthCanChi(lunarMonth: Int, lunarYear: Int) -> String {
        let c = (lunarYear * 12 + lunarMonth + 3) % 10
        let ch = (lunarMonth + 1) % 12
        return "\(can[(c + 10) % 10]) \(chi[(ch + 12) % 12])"
    }

    public static func dayCanChi(jd: Int) -> String {
        let c = (jd + 9) % 10
        let ch = (jd + 1) % 12
        return "\(can[(c + 10) % 10]) \(chi[(ch + 12) % 12])"
    }

    public static func zodiacAnimal(year: Int) -> String {
        animals[((year + 8) % 12 + 12) % 12]
    }

    public static func zodiacEmoji(year: Int) -> String {
        animalEmojis[((year + 8) % 12 + 12) % 12]
    }

    public static func dayElement(jd: Int) -> String {
        let c = ((jd + 9) % 10 + 10) % 10
        let ch = ((jd + 1) % 12 + 12) % 12
        let canVal = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5][c]
        let chiVal = [0, 0, 1, 1, 2, 2, 0, 0, 1, 1, 2, 2][ch]
        var sum = canVal + chiVal
        if sum > 5 { sum -= 5 }
        return elements[(sum - 1) % 5]
    }

    public static func luckyHours(jd: Int) -> [String] {
        let dayChi = ((jd + 1) % 12 + 12) % 12
        let table: [Int: [Int]] = [
            0: [0, 1, 3, 6, 8, 9],   // Tý, Ngọ
            6: [0, 1, 3, 6, 8, 9],
            1: [2, 3, 5, 8, 10, 11], // Sửu, Mùi
            7: [2, 3, 5, 8, 10, 11],
            2: [0, 1, 4, 5, 7, 10],  // Dần, Thân
            8: [0, 1, 4, 5, 7, 10],
            3: [0, 2, 3, 6, 7, 9],   // Mão, Dậu
            9: [0, 2, 3, 6, 7, 9],
            4: [2, 4, 5, 8, 9, 11],  // Thìn, Tuất
            10: [2, 4, 5, 8, 9, 11],
            5: [1, 4, 6, 7, 10, 11], // Tỵ, Hợi
            11: [1, 4, 6, 7, 10, 11]
        ]
        let indices = table[dayChi] ?? [0, 1, 3, 6, 8, 9]
        return indices.map { chiHoursShort[$0] }
    }

    public static func isHoangDaoDay(lunarMonth: Int, jd: Int) -> Bool {
        let dayChi = ((jd + 1) % 12 + 12) % 12
        let hoangDaoByMonth: [Int: Set<Int>] = [
            1: [0, 1, 4, 5, 7, 10],  7: [0, 1, 4, 5, 7, 10],
            2: [2, 3, 6, 7, 9, 0],   8: [2, 3, 6, 7, 9, 0],
            3: [4, 5, 8, 9, 11, 2],  9: [4, 5, 8, 9, 11, 2],
            4: [6, 7, 10, 11, 1, 4], 10: [6, 7, 10, 11, 1, 4],
            5: [8, 9, 0, 1, 3, 6],   11: [8, 9, 0, 1, 3, 6],
            6: [10, 11, 2, 3, 5, 8], 12: [10, 11, 2, 3, 5, 8]
        ]
        return hoangDaoByMonth[lunarMonth]?.contains(dayChi) ?? true
    }

    public static func solarTerm(jd: Int) -> String {
        let deg = sunLongitude(Double(jd) + 0.5 - 7.0 / 24.0) * 180.0 / Double.pi
        let idx = Int(floor(deg / 15.0)) % 24
        return solarTerms[(idx + 24) % 24]
    }

    public static func lunarHoliday(day: Int, month: Int) -> String? {
        switch (day, month) {
        case (1, 1): return "Mùng 1 Tết Nguyên Đán"
        case (2, 1): return "Mùng 2 Tết"
        case (3, 1): return "Mùng 3 Tết"
        case (15, 1): return "Rằm tháng Giêng"
        case (3, 3): return "Tết Hàn Thực"
        case (10, 3): return "Giỗ Tổ Hùng Vương"
        case (15, 4): return "Lễ Phật Đản"
        case (5, 5): return "Tết Đoan Ngọ"
        case (15, 7): return "Lễ Vu Lan"
        case (15, 8): return "Tết Trung Thu"
        case (23, 12): return "Ông Công Ông Táo"
        case (30, 12): return "Giao Thừa"
        default: return nil
        }
    }

    public static func solarHoliday(date: Date) -> String? {
        let cal = Calendar.current
        let d = cal.component(.day, from: date)
        let m = cal.component(.month, from: date)
        switch (d, m) {
        case (1, 1): return "Tết Dương Lịch"
        case (14, 2): return "Lễ Tình Nhân"
        case (8, 3): return "Quốc tế Phụ nữ"
        case (30, 4): return "Giải phóng miền Nam"
        case (1, 5): return "Quốc tế Lao động"
        case (1, 6): return "Quốc tế Thiếu nhi"
        case (2, 9): return "Quốc khánh Việt Nam"
        case (20, 10): return "Phụ nữ Việt Nam"
        case (20, 11): return "Nhà giáo Việt Nam"
        case (24, 12): return "Đêm Giáng sinh"
        case (25, 12): return "Lễ Giáng sinh"
        default: return nil
        }
    }

    /// Finds the next Lunar New Year (Mùng 1 Tết) date from a given reference date.
    public static func nextTetDate(from date: Date = Date()) -> Date {
        let cal = Calendar.current
        let start = cal.startOfDay(for: date)
        for offset in 0...400 {
            if let candidate = cal.date(byAdding: .day, value: offset, to: start) {
                let lunar = convertSolarToLunar(candidate)
                if lunar.day == 1 && lunar.month == 1 && !lunar.isLeapMonth {
                    if offset > 0 { return candidate }
                }
            }
        }
        return cal.date(byAdding: .day, value: 30, to: start) ?? date
    }

    public static func moonPhase(for date: Date = Date()) -> MoonPhaseInfo {
        let synodicMonth = 29.53058867
        // Known new moon: 2000-01-06 18:14 UTC
        let knownNewMoon: TimeInterval = 947182440
        let daysSince = (date.timeIntervalSince1970 - knownNewMoon) / 86400.0
        var age = daysSince.truncatingRemainder(dividingBy: synodicMonth)
        if age < 0 { age += synodicMonth }
        let phaseRatio = age / synodicMonth
        let illumination = Int(round((1.0 - cos(phaseRatio * 2.0 * Double.pi)) / 2.0 * 100.0))

        let fullMoonAge = synodicMonth / 2.0
        var daysToFull = Int(ceil(fullMoonAge - age))
        if daysToFull < 0 { daysToFull = Int(ceil(synodicMonth + fullMoonAge - age)) }

        let (name, symbol): (String, String) = {
            switch phaseRatio {
            case 0..<0.03, 0.97...1.0: return ("Trăng non", "moonphase.new.moon")
            case 0.03..<0.22: return ("Trăng lưỡi liềm đầu", "moonphase.waxing.crescent")
            case 0.22..<0.28: return ("Bán nguyệt đầu", "moonphase.first.quarter")
            case 0.28..<0.47: return ("Trăng khuyết đầu", "moonphase.waxing.gibbous")
            case 0.47..<0.53: return ("Trăng tròn (Rằm)", "moonphase.full.moon")
            case 0.53..<0.72: return ("Trăng khuyết cuối", "moonphase.waning.gibbous")
            case 0.72..<0.78: return ("Bán nguyệt cuối", "moonphase.last.quarter")
            default: return ("Trăng lưỡi liềm cuối", "moonphase.waning.crescent")
            }
        }()
        return MoonPhaseInfo(illuminationPercent: illumination, phaseNameVi: name, sfSymbol: symbol, daysToFullMoon: daysToFull, ageDays: age)
    }

    public static func daylightInfo(for date: Date = Date(), latitude: Double = 21.0285, longitude: Double = 105.8542) -> DaylightInfo {
        let cal = Calendar.current
        let dayOfYear = Double(cal.ordinality(of: .day, in: .year, for: date) ?? 1)
        let latRad = latitude * Double.pi / 180.0
        let declination = 23.44 * Double.pi / 180.0 * sin(2.0 * Double.pi * (284.0 + dayOfYear) / 365.0)
        let cosH = max(-1.0, min(1.0, -tan(latRad) * tan(declination)))
        let halfDayHours = acos(cosH) * 180.0 / Double.pi / 15.0
        let solarNoonHours = 12.0 - (longitude - 105.0) / 15.0 // UTC+7 meridian = 105E
        let sunriseH = solarNoonHours - halfDayHours
        let sunsetH = solarNoonHours + halfDayHours

        let startOfDay = cal.startOfDay(for: date)
        let sunrise = startOfDay.addingTimeInterval(sunriseH * 3600)
        let sunset = startOfDay.addingTimeInterval(sunsetH * 3600)
        let total = max(1, sunset.timeIntervalSince(sunrise))
        let elapsed = date.timeIntervalSince(sunrise)
        let progress = max(0, min(1, elapsed / total))
        let isDay = date >= sunrise && date <= sunset
        return DaylightInfo(sunrise: sunrise, sunset: sunset, progress: progress, isDaytime: isDay, daylightMinutes: Int(total / 60))
    }

    public static func yearProgress(for date: Date = Date()) -> (dayOfYear: Int, totalDays: Int, daysLeft: Int, fraction: Double) {
        let cal = Calendar.current
        let dayOfYear = cal.ordinality(of: .day, in: .year, for: date) ?? 1
        let range = cal.range(of: .day, in: .year, for: date)
        let totalDays = range?.count ?? 365
        let daysLeft = max(0, totalDays - dayOfYear)
        return (dayOfYear, totalDays, daysLeft, Double(dayOfYear) / Double(totalDays))
    }
}
