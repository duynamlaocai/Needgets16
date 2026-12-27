import SwiftUI

// MARK: - 1. Giờ & Lịch Cards

struct LunarCalendarWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)
        let cal = Calendar.current
        let solarDay = cal.component(.day, from: date)
        let solarMonth = cal.component(.month, from: date)
        let solarYear = cal.component(.year, from: date)
        let weekday = Self.viWeekday(date)
        let holiday = lunar.vietnameseHoliday ?? LunarCalendarEngine.solarHoliday(date: date)

        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                Text(weekday.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundColor(design.palette.accentColor)
                Spacer()
                Text(lunar.isHoangDaoDay ? "Hoàng đạo" : "Hắc đạo")
                    .font(.system(size: 9, weight: .semibold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(design.palette.cardOverlay)
                    .clipShape(Capsule())
            }

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("\(solarDay)")
                    .font(design.fontStyle.font(size: sizeClass == .small ? 44 : 52, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Tháng \(solarMonth), \(solarYear)")
                        .font(.system(size: 12, weight: .semibold))
                    Text("ÂL \(lunar.shortString) · \(lunar.yearCanChi)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(design.palette.accentColor)
                    if sizeClass != .small {
                        Text("Ngày \(lunar.dayCanChi) · Hành \(lunar.dayElement)")
                            .font(.system(size: 11))
                            .foregroundColor(design.palette.secondaryText)
                    }
                }
                Spacer(minLength: 0)
            }

            if let holiday {
                Text("✦ \(holiday)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(design.palette.accentColor)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            if design.showLuckyHours {
                VStack(alignment: .leading, spacing: 2) {
                    if sizeClass != .small {
                        Text("GIỜ HOÀNG ĐẠO · \(lunar.solarTerm.uppercased())")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(design.palette.secondaryText)
                    }
                    Text(sizeClass == .small
                         ? "Giờ tốt: \(lunar.luckyHours.prefix(3).joined(separator: "·"))"
                         : lunar.luckyHoursCompact)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                }
            }
        }
    }

    static func viWeekday(_ date: Date) -> String {
        let wd = Calendar.current.component(.weekday, from: date)
        switch wd {
        case 1: return "Chủ Nhật"
        case 2: return "Thứ Hai"
        case 3: return "Thứ Ba"
        case 4: return "Thứ Tư"
        case 5: return "Thứ Năm"
        case 6: return "Thứ Sáu"
        default: return "Thứ Bảy"
        }
    }
}

struct MonthCalendarWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    private let headers = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]

    var body: some View {
        let cal = Calendar.current
        let month = cal.component(.month, from: date)
        let year = cal.component(.year, from: date)
        let today = cal.component(.day, from: date)
        let firstOfMonth = cal.date(from: DateComponents(year: year, month: month, day: 1)) ?? date
        let daysInMonth = cal.range(of: .day, in: .month, for: date)?.count ?? 30
        let firstWeekday = cal.component(.weekday, from: firstOfMonth) // 1=Sun, 2=Mon...
        let leadingBlanks = (firstWeekday + 5) % 7
        let totalCells = leadingBlanks + daysInMonth
        let rows = Int(ceil(Double(totalCells) / 7.0))

        VStack(spacing: 4) {
            HStack {
                Text("Tháng \(month) / \(year)")
                    .font(design.fontStyle.font(size: sizeClass == .small ? 12 : 14, weight: .bold))
                Spacer()
                let lunar = LunarCalendarEngine.convertSolarToLunar(date)
                Text("ÂL \(lunar.shortString)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(design.palette.accentColor)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 7), spacing: sizeClass == .large ? 6 : 2) {
                ForEach(headers, id: \.self) { h in
                    Text(h)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(design.palette.secondaryText)
                }

                ForEach(0..<(rows * 7), id: \.self) { idx in
                    let dayNum = idx - leadingBlanks + 1
                    if dayNum >= 1 && dayNum <= daysInMonth {
                        let isToday = dayNum == today
                        let lunar = LunarCalendarEngine.convertSolarToLunar(day: dayNum, month: month, year: year)
                        VStack(spacing: 0) {
                            Text("\(dayNum)")
                                .font(.system(size: sizeClass == .large ? 12 : 9, weight: isToday ? .heavy : .semibold))
                                .foregroundColor(isToday ? design.palette.backgroundColors.first : design.palette.primaryText)
                            if design.showLunar && sizeClass == .large {
                                Text(lunar.dayDisplay)
                                    .font(.system(size: 7.5, weight: (lunar.day == 1 || lunar.day == 15) ? .bold : .regular))
                                    .foregroundColor(isToday ? design.palette.backgroundColors.first?.opacity(0.85) : ((lunar.day == 1 || lunar.day == 15) ? design.palette.accentColor : design.palette.secondaryText))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, sizeClass == .large ? 3 : 1.5)
                        .background(isToday ? design.palette.accentColor : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                    } else {
                        Text("")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }
}

struct FlipClockWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let cal = Calendar.current
        let h = String(format: "%02d", cal.component(.hour, from: date))
        let m = String(format: "%02d", cal.component(.minute, from: date))
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)

        VStack(spacing: 8) {
            HStack(spacing: 8) {
                flipTile(h)
                flipTile(m)
            }
            if sizeClass != .small {
                HStack {
                    Text(LunarCalendarWidgetCard.viWeekday(date))
                        .font(.system(size: 11, weight: .semibold))
                    Spacer()
                    Text("Âm lịch \(lunar.shortString)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(design.palette.accentColor)
                }
            }
        }
    }

    private func flipTile(_ text: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(design.palette.cardOverlay)
            Text(text)
                .font(design.fontStyle.font(size: sizeClass == .small ? 40 : 54, weight: .bold))
                .minimumScaleFactor(0.6)
            Rectangle()
                .fill(design.palette.backgroundColors.first?.opacity(0.6) ?? Color.black.opacity(0.4))
                .frame(height: 1.5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AnalogClockWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let cal = Calendar.current
        let hour = Double(cal.component(.hour, from: date) % 12)
        let minute = Double(cal.component(.minute, from: date))
        let hourAngle = Angle.degrees((hour + minute / 60.0) * 30.0)
        let minuteAngle = Angle.degrees(minute * 6.0)

        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                Circle()
                    .stroke(design.palette.primaryText.opacity(0.2), lineWidth: 2)
                ForEach(0..<12) { tick in
                    Rectangle()
                        .fill(tick % 3 == 0 ? design.palette.accentColor : design.palette.secondaryText)
                        .frame(width: tick % 3 == 0 ? 2.5 : 1.2, height: tick % 3 == 0 ? 8 : 4)
                        .offset(y: -side / 2 + 8)
                        .rotationEffect(.degrees(Double(tick) * 30))
                }
                // Hour hand
                Capsule()
                    .fill(design.palette.primaryText)
                    .frame(width: 4, height: side * 0.27)
                    .offset(y: -side * 0.135)
                    .rotationEffect(hourAngle)
                // Minute hand
                Capsule()
                    .fill(design.palette.accentColor)
                    .frame(width: 2.5, height: side * 0.37)
                    .offset(y: -side * 0.185)
                    .rotationEffect(minuteAngle)
                Circle()
                    .fill(design.palette.accentColor)
                    .frame(width: 7, height: 7)
            }
            .frame(width: side, height: side)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

struct WordClockWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let cal = Calendar.current
        let h = cal.component(.hour, from: date)
        let m = cal.component(.minute, from: date)
        VStack(alignment: .leading, spacing: 6) {
            Text("BÂY GIỜ LÀ")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(design.palette.accentColor)
            Text("\(h) giờ\n\(m == 0 ? "đúng" : "\(m) phút")")
                .font(design.fontStyle.font(size: 24, weight: .bold))
                .lineSpacing(2)
            Spacer(minLength: 0)
            Text(LunarCalendarWidgetCard.viWeekday(date))
                .font(.system(size: 11))
                .foregroundColor(design.palette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WorldClockWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let cities = sizeClass == .small ? Array(design.worldClockCities.prefix(3)) : design.worldClockCities
        VStack(alignment: .leading, spacing: 6) {
            Text("GIỜ THẾ GIỚI")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(design.palette.accentColor)
            ForEach(cities, id: \.self) { tzID in
                HStack {
                    Text(cityName(from: tzID))
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Text(timeString(for: tzID))
                        .font(design.fontStyle.font(size: 13, weight: .bold))
                }
                .padding(.vertical, 2)
            }
            Spacer(minLength: 0)
        }
    }

    private func cityName(from id: String) -> String {
        if id.contains("Ho_Chi_Minh") { return "Việt Nam" }
        return id.split(separator: "/").last.map { String($0).replacingOccurrences(of: "_", with: " ") } ?? id
    }

    private func timeString(for id: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.timeZone = TimeZone(identifier: id) ?? .current
        return f.string(from: date)
    }
}

struct YearProgressWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let yp = LunarCalendarEngine.yearProgress(for: date)
        let pct = Int(round(yp.fraction * 100))
        let year = Calendar.current.component(.year, from: date)

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(year)")
                    .font(design.fontStyle.font(size: 18, weight: .bold))
                Spacer()
                Text("\(pct)%")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(design.palette.accentColor)
            }

            // Dot matrix representation (52 dots = 52 weeks)
            let cols = sizeClass == .small ? 13 : 26
            let passedDots = Int(round(yp.fraction * 52.0))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: cols), spacing: 3) {
                ForEach(0..<52, id: \.self) { i in
                    Circle()
                        .fill(i < passedDots ? design.palette.accentColor : design.palette.primaryText.opacity(0.18))
                        .frame(width: sizeClass == .small ? 5 : 6, height: sizeClass == .small ? 5 : 6)
                }
            }

            Spacer(minLength: 0)
            Text("Ngày \(yp.dayOfYear)/\(yp.totalDays) · Còn \(yp.daysLeft) ngày")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(design.palette.secondaryText)
        }
    }
}

// MARK: - 2. Đếm ngày Cards

struct CountdownWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let cal = Calendar.current
        let startToday = cal.startOfDay(for: date)

        let (bigNumber, unitText, subInfo): (String, String, String) = {
            switch design.kind {
            case .tetCountdown:
                let nextTet = LunarCalendarEngine.nextTetDate(from: date)
                let days = max(0, cal.dateComponents([.day], from: startToday, to: cal.startOfDay(for: nextTet)).day ?? 0)
                let lunarNext = LunarCalendarEngine.convertSolarToLunar(nextTet)
                return ("\(days)", "ngày đến Tết", "Năm \(lunarNext.yearCanChi) \(lunarNext.zodiacEmoji)")
            case .daysSince:
                let days = max(0, cal.dateComponents([.day], from: cal.startOfDay(for: design.startDate), to: startToday).day ?? 0)
                return ("\(days)", "ngày đã qua", formatDate(design.startDate))
            case .pregnancy:
                let daysLeft = max(0, cal.dateComponents([.day], from: startToday, to: cal.startOfDay(for: design.targetDate)).day ?? 0)
                let elapsed = max(0, 280 - daysLeft)
                return ("\(elapsed / 7)t \(elapsed % 7)n", "tuần thai", "Còn \(daysLeft) ngày dự sinh")
            case .renewal:
                let days = max(0, cal.dateComponents([.day], from: startToday, to: cal.startOfDay(for: design.targetDate)).day ?? 0)
                return ("\(days)", "ngày gia hạn", design.renewalPrice)
            default:
                let days = max(0, cal.dateComponents([.day], from: startToday, to: cal.startOfDay(for: design.targetDate)).day ?? 0)
                return ("\(days)", "ngày nữa", formatDate(design.targetDate))
            }
        }()

        VStack(alignment: .leading, spacing: 4) {
            Text(design.title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(design.palette.accentColor)
                .lineLimit(1)
            Spacer(minLength: 0)
            Text(bigNumber)
                .font(design.fontStyle.font(size: sizeClass == .small ? 42 : 50, weight: .bold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(unitText)
                .font(.system(size: 12, weight: .semibold))
            Text(subInfo)
                .font(.system(size: 10))
                .foregroundColor(design.palette.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yyyy"
        return f.string(from: d)
    }
}

struct WorkdayWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        let nowMin = Double(hour * 60 + minute)
        let startMin = Double(design.workdayStartHour * 60)
        let rawEndMin = Double(design.workdayEndHour * 60)
        let endMin = rawEndMin <= startMin ? rawEndMin + 24 * 60 : rawEndMin
        let progress = max(0, min(1, (nowMin - startMin) / max(1, endMin - startMin)))
        let pct = Int(round(progress * 100))

        VStack(alignment: .leading, spacing: 8) {
            Text("GIỜ LÀM VIỆC")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(design.palette.accentColor)
            Text("\(pct)%")
                .font(design.fontStyle.font(size: 38, weight: .bold))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(design.palette.cardOverlay)
                    Capsule().fill(design.palette.accentColor)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 8)
            Spacer(minLength: 0)
            Text("\(design.workdayStartHour):00 – \(design.workdayEndHour):00")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(design.palette.secondaryText)
        }
    }
}

// MARK: - 3. Việc cần làm & 4. Sức khỏe Cards

struct TodoWidgetCard: View {
    let design: WidgetDesign
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let maxItems = sizeClass == .large ? 7 : 3
        let remaining = design.tasks.filter { !$0.isDone }.count
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(design.title)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                Spacer()
                Text("\(remaining) việc")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(design.palette.accentColor)
            }
            ForEach(design.tasks.prefix(maxItems)) { item in
                HStack(spacing: 6) {
                    Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 13))
                        .foregroundColor(item.isDone ? design.palette.accentColor : design.palette.secondaryText)
                    Text(item.title)
                        .font(.system(size: 12, weight: .medium))
                        .strikethrough(item.isDone)
                        .opacity(item.isDone ? 0.55 : 1)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

struct HabitWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        let checkedToday = design.habitCheckedDate == NeedgetsStore.todayKey()
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(design.title)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                Spacer()
                Image(systemName: checkedToday ? "checkmark.seal.fill" : "flame.fill")
                    .foregroundColor(design.palette.accentColor)
            }
            Spacer(minLength: 0)
            Text("\(design.habitStreak)🔥")
                .font(design.fontStyle.font(size: 36, weight: .bold))
            Text(checkedToday ? "Đã hoàn thành hôm nay" : "Chạm để đánh dấu hôm nay")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(design.palette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FocusTimerWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let remainingSec: Int = {
            if let end = design.focusEndDate, end > date {
                return Int(end.timeIntervalSince(date))
            }
            return design.focusMinutes * 60
        }()
        let mm = String(format: "%02d", remainingSec / 60)
        let ss = String(format: "%02d", remainingSec % 60)

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: design.kind == .kidsTimer ? "figure.2.and.child.holdinghands" : "timer")
                    .foregroundColor(design.palette.accentColor)
                Text(design.title)
                    .font(.system(size: 11, weight: .bold))
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Text("\(mm):\(ss)")
                .font(design.fontStyle.font(size: 36, weight: .bold))
                .minimumScaleFactor(0.7)
            Text(design.focusEndDate != nil && (design.focusEndDate! > date) ? "Đang chạy..." : "Mở để bắt đầu \(design.focusMinutes) phút")
                .font(.system(size: 10))
                .foregroundColor(design.palette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WaterTallyWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        let progress = min(1.0, Double(design.counterValue) / Double(max(1, design.counterGoal)))
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(design.title)
                    .font(.system(size: 11, weight: .bold))
                    .lineLimit(1)
                Spacer()
                Image(systemName: "drop.fill")
                    .foregroundColor(design.palette.accentColor)
            }
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(design.counterValue)")
                    .font(design.fontStyle.font(size: 40, weight: .bold))
                Text("/ \(design.counterGoal) \(design.counterLabel)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(design.palette.secondaryText)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(design.palette.cardOverlay)
                    Capsule().fill(design.palette.accentColor)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 7)
        }
    }
}

struct MedicationWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "pills.fill")
                    .foregroundColor(design.palette.accentColor)
                Text(design.title)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
            }
            ForEach(design.medications.prefix(3)) { dose in
                HStack {
                    Image(systemName: dose.takenToday ? "checkmark.circle.fill" : "clock")
                        .font(.system(size: 12))
                        .foregroundColor(dose.takenToday ? design.palette.accentColor : design.palette.secondaryText)
                    Text(dose.name)
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Text(dose.timeText)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(design.palette.secondaryText)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

struct MoodWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        VStack(spacing: 6) {
            Text(design.moodEmoji)
                .font(.system(size: 46))
            Text(design.moodLabel)
                .font(design.fontStyle.font(size: 15, weight: .bold))
            Text("Tâm trạng hôm nay")
                .font(.system(size: 10))
                .foregroundColor(design.palette.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct HealthStepsWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        let health = LiveSystemSnapshot.load().health
        let steps = health.steps
        let pct = min(1.0, Double(steps) / Double(max(1, design.stepGoal)))
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "figure.walk")
                    .foregroundColor(design.palette.accentColor)
                Text("Sức khỏe")
                    .font(.system(size: 11, weight: .bold))
                Spacer()
                Text("\(Int(pct * 100))%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(design.palette.accentColor)
            }
            Spacer(minLength: 0)
            Text(health.isAuthorized ? "\(steps)" : "Chưa bật")
                .font(design.fontStyle.font(size: health.isAuthorized ? 32 : 20, weight: .bold))
            Text(health.isAuthorized
                 ? String(format: "%.1f km · %d kcal", health.distanceKm, health.activeCalories)
                 : "Bật Sức khỏe trong Cài đặt")
                .font(.system(size: 10))
                .foregroundColor(design.palette.secondaryText)
                .lineLimit(1)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(design.palette.cardOverlay)
                    Capsule().fill(design.palette.accentColor)
                        .frame(width: geo.size.width * pct)
                }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - 5. Thời tiết, 6. Câu chữ, 7. Ảnh/Nhạc, 8. Tự thiết kế

struct WeatherAQIWidgetCard: View {
    let design: WidgetDesign
    let weather: WeatherSnapshot
    let useVNAQI: Bool
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let aqiVal = useVNAQI ? weather.vnAQI : weather.usAQI
        let aqiLabel = useVNAQI ? "VN_AQI" : "US AQI"

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(weather.cityName)
                    .font(.system(size: 12, weight: .bold))
                    .lineLimit(1)
                Spacer()
                Image(systemName: weather.sfSymbol)
                    .font(.system(size: 18))
                    .foregroundColor(design.palette.accentColor)
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(Int(round(weather.temperatureC)))°")
                    .font(design.fontStyle.font(size: 40, weight: .bold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(weather.conditionVi)
                        .font(.system(size: 11, weight: .semibold))
                    Text("Cảm giác \(Int(round(weather.feelsLikeC)))° · UV \(weather.uvIndex)")
                        .font(.system(size: 10))
                        .foregroundColor(design.palette.secondaryText)
                }
            }

            Spacer(minLength: 0)

            HStack {
                Text("\(aqiLabel) \(aqiVal) · \(weather.aqiStatusVi)")
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(design.palette.cardOverlay)
                    .clipShape(Capsule())
                Spacer()
                if sizeClass != .small {
                    Text("Mưa \(weather.rainChance)% · Ẩm \(weather.humidity)%")
                        .font(.system(size: 10))
                        .foregroundColor(design.palette.secondaryText)
                }
            }
        }
    }
}

struct DaylightWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let dl = LunarCalendarEngine.daylightInfo(for: date)
        let f = DateFormatter()
        f.dateFormat = "HH:mm"

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: dl.isDaytime ? "sun.max.fill" : "moon.stars.fill")
                    .foregroundColor(design.palette.accentColor)
                Text("Mặt trời")
                    .font(.system(size: 12, weight: .bold))
            }
            Spacer(minLength: 0)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(design.palette.cardOverlay)
                    Capsule().fill(design.palette.accentColor)
                        .frame(width: geo.size.width * dl.progress)
                }
            }
            .frame(height: 8)
            HStack {
                VStack(alignment: .leading) {
                    Text("Mọc")
                        .font(.system(size: 9))
                        .foregroundColor(design.palette.secondaryText)
                    Text(f.string(from: dl.sunrise))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Lặn")
                        .font(.system(size: 9))
                        .foregroundColor(design.palette.secondaryText)
                    Text(f.string(from: dl.sunset))
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                }
            }
        }
    }
}

struct MoonPhaseWidgetCard: View {
    let design: WidgetDesign
    let date: Date
    let sizeClass: WidgetPreviewSize

    var body: some View {
        let moon = LunarCalendarEngine.moonPhase(for: date)
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: moon.sfSymbol)
                    .font(.system(size: 32))
                    .foregroundColor(design.palette.accentColor)
                Spacer()
                Text("\(moon.illuminationPercent)%")
                    .font(design.fontStyle.font(size: 22, weight: .bold))
            }
            Spacer(minLength: 0)
            Text(moon.phaseNameVi)
                .font(.system(size: 13, weight: .bold))
                .lineLimit(1)
            Text("ÂL \(lunar.shortString) · Còn \(moon.daysToFullMoon) ngày đến Rằm")
                .font(.system(size: 10))
                .foregroundColor(design.palette.secondaryText)
                .lineLimit(2)
        }
    }
}

struct QuoteNoteWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(design.title.uppercased())
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(design.palette.accentColor)
            Spacer(minLength: 0)
            Text(design.noteText)
                .font(design.fontStyle.font(size: 15, weight: .medium))
                .lineSpacing(3)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct VocabWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        let daily = FengShuiEngine.wordOfTheDay()
        let word = (design.vocabFront == "Serendipity" || design.vocabFront.isEmpty) ? daily.word : design.vocabFront
        let meaning = (design.vocabFront == "Serendipity" || design.vocabFront.isEmpty) ? "\(daily.phonetic) · \(daily.meaningVi)" : design.vocabBack
        VStack(alignment: .leading, spacing: 6) {
            Text("TỪ VỰNG HÔM NAY")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(design.palette.accentColor)
            Spacer(minLength: 0)
            Text(word)
                .font(design.fontStyle.font(size: 22, weight: .bold))
                .minimumScaleFactor(0.7)
            Text(meaning)
                .font(.system(size: 11))
                .foregroundColor(design.palette.secondaryText)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct GreetingWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let h = Calendar.current.component(.hour, from: date)
        let greet = h < 12 ? "Chào buổi sáng" : (h < 18 ? "Chào buổi chiều" : "Chào buổi tối")
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)

        VStack(alignment: .leading, spacing: 6) {
            Text("\(greet),")
                .font(design.fontStyle.font(size: 20, weight: .bold))
            Text(design.userName)
                .font(design.fontStyle.font(size: 24, weight: .heavy))
                .foregroundColor(design.palette.accentColor)
            Spacer(minLength: 0)
            Text("Âm lịch \(lunar.shortString) · \(lunar.dayCanChi)")
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(design.palette.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PhotoFrameWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)
        VStack(alignment: .leading) {
            Spacer()
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(design.title)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Text("ÂL \(lunar.shortString)")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                if design.photoFileName == nil {
                    Image(systemName: "photo.badge.plus")
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
}

struct MusicWidgetCard: View {
    let design: WidgetDesign

    var body: some View {
        let music = LiveSystemSnapshot.load().music
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: music.isPlaying ? "waveform" : "music.note")
                    .padding(8)
                    .background(design.palette.cardOverlay)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(music.title)
                        .font(.system(size: 12, weight: .bold))
                        .lineLimit(1)
                    Text(music.artist)
                        .font(.system(size: 10))
                        .foregroundColor(design.palette.secondaryText)
                        .lineLimit(1)
                }
                Spacer()
            }
            Spacer(minLength: 0)
            HStack(spacing: 22) {
                Spacer()
                Image(systemName: "backward.fill")
                Image(systemName: music.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(design.palette.accentColor)
                Image(systemName: "forward.fill")
                Spacer()
            }
            .font(.system(size: 15))
        }
    }
}

struct CustomCanvasWidgetCard: View {
    let design: WidgetDesign
    let date: Date

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(design.customElements) { el in
                    elementView(el)
                        .position(x: geo.size.width * el.x, y: geo.size.height * el.y)
                }
            }
        }
    }

    @ViewBuilder
    private func elementView(_ el: CustomCanvasElement) -> some View {
        let color = el.useAccentColor ? design.palette.accentColor : design.palette.primaryText
        switch el.kind {
        case .text:
            Text(resolveTokens(el.text))
                .font(design.fontStyle.font(size: el.fontSize, weight: el.isBold ? .bold : .regular))
                .foregroundColor(color)
                .multilineTextAlignment(.center)
        case .symbol:
            Image(systemName: el.symbolName)
                .font(.system(size: el.fontSize, weight: .semibold))
                .foregroundColor(color)
        case .moon:
            let moon = LunarCalendarEngine.moonPhase(for: date)
            Image(systemName: moon.sfSymbol)
                .font(.system(size: el.fontSize))
                .foregroundColor(color)
        case .counter:
            Text("\(design.counterValue)")
                .font(design.fontStyle.font(size: el.fontSize, weight: .bold))
                .foregroundColor(color)
        case .progress:
            let yp = LunarCalendarEngine.yearProgress(for: date)
            Text("\(Int(round(yp.fraction * 100)))%")
                .font(design.fontStyle.font(size: el.fontSize, weight: .bold))
                .foregroundColor(color)
        case .shape:
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.25))
                .frame(width: el.fontSize * 2.5, height: el.fontSize)
        }
    }

    private func resolveTokens(_ raw: String) -> String {
        let lunar = LunarCalendarEngine.convertSolarToLunar(date)
        let moon = LunarCalendarEngine.moonPhase(for: date)
        let yp = LunarCalendarEngine.yearProgress(for: date)
        let tf = DateFormatter()
        tf.dateFormat = "HH:mm"
        let df = DateFormatter()
        df.dateFormat = "dd/MM/yyyy"
        let h = Calendar.current.component(.hour, from: date)
        let greet = h < 12 ? "Chào buổi sáng" : (h < 18 ? "Chào buổi chiều" : "Chào buổi tối")

        return raw
            .replacingOccurrences(of: "{lunar}", with: lunar.shortString)
            .replacingOccurrences(of: "{canChi}", with: lunar.dayCanChi)
            .replacingOccurrences(of: "{date}", with: df.string(from: date))
            .replacingOccurrences(of: "{time}", with: tf.string(from: date))
            .replacingOccurrences(of: "{weekday}", with: LunarCalendarWidgetCard.viWeekday(date))
            .replacingOccurrences(of: "{yearProgress}", with: "\(Int(round(yp.fraction * 100)))%")
            .replacingOccurrences(of: "{daysToFullMoon}", with: "\(moon.daysToFullMoon)")
            .replacingOccurrences(of: "{greeting}", with: greet)
    }
}
