import SwiftUI

struct LunarCalendarDetailView: View {
    @EnvironmentObject var store: NeedgetsStore
    @State private var displayedMonth: Date = Date()
    @State private var selectedDate: Date = Date()

    private let headers = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]

    var body: some View {
        let lunar = LunarCalendarEngine.convertSolarToLunar(selectedDate)
        let moon = LunarCalendarEngine.moonPhase(for: selectedDate)
        let holiday = lunar.vietnameseHoliday ?? LunarCalendarEngine.solarHoliday(date: selectedDate)

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Hero Daily Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(LunarCalendarWidgetCard.viWeekday(selectedDate).uppercased())
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: 0xFFD57E))
                            Spacer()
                            Text(lunar.isHoangDaoDay ? "✦ Ngày Hoàng Đạo" : "Ngày Hắc Đạo")
                                .font(.system(size: 11, weight: .semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.16))
                                .clipShape(Capsule())
                        }

                        HStack(alignment: .lastTextBaseline, spacing: 14) {
                            Text("\(Calendar.current.component(.day, from: selectedDate))")
                                .font(.system(size: 64, weight: .bold, design: .serif))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Tháng \(Calendar.current.component(.month, from: selectedDate)), \(Calendar.current.component(.year, from: selectedDate))")
                                    .font(.headline)
                                Text("Âm lịch: \(lunar.day)/\(lunar.month)\(lunar.isLeapMonth ? " (Nhuận)" : "") · \(lunar.yearCanChi) \(lunar.zodiacEmoji)")
                                    .font(.subheadline)
                                    .foregroundColor(Color(hex: 0xFFD57E))
                                Text("Ngày \(lunar.dayCanChi) · Tháng \(lunar.monthCanChi)")
                                    .font(.caption)
                                    .opacity(0.85)
                            }
                            Spacer()
                        }

                        if let holiday {
                            Text("🎉 \(holiday)")
                                .font(.subheadline.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.16))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Divider().overlay(Color.white.opacity(0.25))

                        HStack {
                            Label("Tiết khí: \(lunar.solarTerm)", systemImage: "leaf.fill")
                            Spacer()
                            Label("Hành \(lunar.dayElement)", systemImage: "sparkles")
                        }
                        .font(.caption)
                        .opacity(0.9)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("GIỜ HOÀNG ĐẠO")
                                .font(.system(size: 10, weight: .bold))
                                .opacity(0.75)
                            Text(lunar.luckyHoursCompact)
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    .padding(18)
                    .foregroundColor(.white)
                    .background(NeedgetsPalette.cinnabar.gradient)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Color(hex: 0x9E261A).opacity(0.25), radius: 12, y: 6)

                    // Month Calendar Grid
                    VStack(spacing: 12) {
                        HStack {
                            Button {
                                changeMonth(-1)
                            } label: {
                                Image(systemName: "chevron.left.circle.fill")
                                    .font(.title3)
                            }
                            Spacer()
                            Text(monthTitle(displayedMonth))
                                .font(.headline)
                            Spacer()
                            Button {
                                changeMonth(1)
                            } label: {
                                Image(systemName: "chevron.right.circle.fill")
                                    .font(.title3)
                            }
                        }
                        .padding(.horizontal, 4)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                            ForEach(headers, id: \.self) { h in
                                Text(h)
                                    .font(.caption2.bold())
                                    .foregroundColor(.secondary)
                            }
                            ForEach(monthDays(), id: \.id) { cell in
                                if let date = cell.date {
                                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                                    let isToday = Calendar.current.isDateInToday(date)
                                    let l = LunarCalendarEngine.convertSolarToLunar(date)
                                    Button {
                                        selectedDate = date
                                    } label: {
                                        VStack(spacing: 2) {
                                            Text("\(Calendar.current.component(.day, from: date))")
                                                .font(.system(size: 15, weight: isSelected || isToday ? .bold : .medium, design: .rounded))
                                                .foregroundColor(isSelected ? .white : (isToday ? Color(hex: 0xC83E2B) : .primary))
                                            Text(l.dayDisplay)
                                                .font(.system(size: 10, weight: (l.day == 1 || l.day == 15) ? .bold : .regular))
                                                .foregroundColor(isSelected ? .white.opacity(0.85) : ((l.day == 1 || l.day == 15) ? Color(hex: 0xC83E2B) : .secondary))
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 6)
                                        .background(isSelected ? Color(hex: 0xC83E2B) : (isToday ? Color(hex: 0xC83E2B).opacity(0.12) : Color.clear))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    Color.clear.frame(height: 36)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    // Extra info cards: Moon + Tet Countdown + Vegetarian Day
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Pha trăng", systemImage: moon.sfSymbol)
                                .font(.caption.bold())
                                .foregroundColor(.indigo)
                            Text(moon.phaseNameVi)
                                .font(.subheadline.bold())
                            Text("\(moon.illuminationPercent)% sáng · Rằm sau \(moon.daysToFullMoon) ngày")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        VStack(alignment: .leading, spacing: 6) {
                            let nextTet = LunarCalendarEngine.nextTetDate(from: Date())
                            let daysToTet = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: nextTet)).day ?? 0)
                            Label("Đếm ngược Tết", systemImage: "sparkles")
                                .font(.caption.bold())
                                .foregroundColor(Color(hex: 0xC83E2B))
                            Text("\(daysToTet) ngày")
                                .font(.title3.bold())
                            Text(lunar.isVegetarianDay ? "Hôm nay là Ngày Chay" : "Tết Nguyên Đán")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Lịch Vạn Niên")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Hôm nay") {
                        selectedDate = Date()
                        displayedMonth = Date()
                    }
                }
            }
        }
    }

    private struct DayCell: Identifiable {
        let id: Int
        let date: Date?
    }

    private func monthDays() -> [DayCell] {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: displayedMonth)
        guard let first = cal.date(from: comps),
              let range = cal.range(of: .day, in: .month, for: first) else { return [] }
        let firstWeekday = cal.component(.weekday, from: first)
        let blanks = (firstWeekday + 5) % 7
        var cells: [DayCell] = []
        for i in 0..<blanks {
            cells.append(DayCell(id: i, date: nil))
        }
        for d in range {
            let dt = cal.date(byAdding: .day, value: d - 1, to: first)
            cells.append(DayCell(id: blanks + d, date: dt))
        }
        return cells
    }

    private func changeMonth(_ delta: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: delta, to: displayedMonth) {
            displayedMonth = next
        }
    }

    private func monthTitle(_ date: Date) -> String {
        let cal = Calendar.current
        return "Tháng \(cal.component(.month, from: date)) năm \(cal.component(.year, from: date))"
    }
}
