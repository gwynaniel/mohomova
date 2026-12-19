import WidgetKit
import SwiftUI

// MARK: - Дані

struct MohoEntry: TimelineEntry {
    let date: Date
    let streak: Int
    let state: StreakState
    let todayXp: Int
    let goal: Int
}

enum StreakState { case done, atRisk, none }

struct Provider: TimelineProvider {
    static let group = "group.ua.astrodwarf.mohomova"

    func placeholder(in context: Context) -> MohoEntry {
        MohoEntry(date: Date(), streak: 7, state: .atRisk, todayXp: 6, goal: 20)
    }

    func getSnapshot(in context: Context, completion: @escaping (MohoEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : load(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MohoEntry>) -> Void) {
        let now = Date()
        let cal = Calendar.current
        let midnight = cal.startOfDay(for: cal.date(byAdding: .day, value: 1, to: now) ?? now)
        let next = cal.date(byAdding: .hour, value: 1, to: now) ?? now
        completion(Timeline(entries: [load(at: now), load(at: midnight)], policy: .after(next)))
    }

    static let fmt: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    func load(at date: Date) -> MohoEntry {
        var streak = 0, freezes = 0, goal = 20, todayXp = 0
        var lastGoal = "", savedDay = ""
        if let raw = UserDefaults(suiteName: Provider.group)?.string(forKey: "widget"),
           let data = raw.data(using: .utf8),
           let o = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            streak = o["streak"] as? Int ?? 0
            freezes = o["freezes"] as? Int ?? 0
            goal = max(1, o["goal"] as? Int ?? 20)
            todayXp = o["todayXp"] as? Int ?? 0
            lastGoal = o["lastGoal"] as? String ?? ""
            savedDay = o["today"] as? String ?? ""
        }
        let today = Provider.fmt.string(from: date)
        if today != savedDay { todayXp = 0 }
        var state: StreakState
        if today == lastGoal {
            state = .done
        } else if lastGoal.isEmpty || streak == 0 {
            state = .none; streak = 0
        } else if let last = Provider.fmt.date(from: lastGoal) {
            let cal = Calendar.current
            let gap = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: cal.startOfDay(for: date)).day ?? 99
            if gap <= 1 || freezes >= gap - 1 { state = .atRisk } else { state = .none; streak = 0 }
        } else {
            state = .none; streak = 0
        }
        return MohoEntry(date: date, streak: streak, state: state, todayXp: todayXp, goal: goal)
    }
}

// MARK: - Піксельна графіка

struct Px { let x: Int, y: Int, w: Int, h: Int; let c: Color }

struct PixelArt: View {
    let cols: Int, rows: Int
    let px: [Px]
    var body: some View {
        Canvas { ctx, size in
            let u = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
            let ox = (size.width - u * CGFloat(cols)) / 2, oy = (size.height - u * CGFloat(rows)) / 2
            for p in px {
                let r = CGRect(x: ox + CGFloat(p.x) * u, y: oy + CGFloat(p.y) * u, width: CGFloat(p.w) * u, height: CGFloat(p.h) * u)
                ctx.fill(Path(r), with: .color(p.c))
            }
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

func flame(_ s: StreakState) -> [Px] {
    let c0: Color, c1: Color
    switch s {
    case .done: c0 = Color(hex: 0xD4573B); c1 = Color(hex: 0xECD062)
    case .atRisk: c0 = Color(hex: 0x6FB3B8); c1 = Color(hex: 0xE9F6F8)
    case .none: c0 = Color(hex: 0x4A6B2A); c1 = Color(hex: 0x5E8436)
    }
    var p = [Px(x: 4, y: 1, w: 2, h: 2, c: c0), Px(x: 3, y: 3, w: 5, h: 3, c: c0), Px(x: 2, y: 5, w: 8, h: 5, c: c0),
             Px(x: 3, y: 10, w: 6, h: 1, c: c0), Px(x: 5, y: 6, w: 2, h: 4, c: c1), Px(x: 4, y: 8, w: 4, h: 2, c: c1)]
    if s == .atRisk {
        p += [Px(x: 8, y: 8, w: 4, h: 4, c: Color(hex: 0xD4573B)), Px(x: 9, y: 8, w: 1, h: 2, c: .white), Px(x: 9, y: 11, w: 1, h: 1, c: .white)]
    }
    return p
}

func mushrooms(_ s: StreakState) -> [Px] {
    let cap: Color, capd: Color, stem: Color, grass: Color, soil: Color
    switch s {
    case .done: cap = Color(hex: 0xD4573B); capd = Color(hex: 0x8C3221); stem = Color(hex: 0xE9DFC4); grass = Color(hex: 0x4A6B2A); soil = Color(hex: 0x23361A)
    case .atRisk: cap = Color(hex: 0x9CC7CC); capd = Color(hex: 0x5F8E94); stem = Color(hex: 0xDFEEF0); grass = Color(hex: 0xDFEEF0); soil = Color(hex: 0x2C4A4F)
    case .none: cap = Color(hex: 0x6B6F5A); capd = Color(hex: 0x4A4D3D); stem = Color(hex: 0xE9DFC4); grass = Color(hex: 0x4A6B2A); soil = Color(hex: 0x23361A)
    }
    let spot = Color(hex: 0xF6EEDC)
    var p = [Px(x: 9, y: 6, w: 4, h: 8, c: stem),
             Px(x: 9, y: 1, w: 6, h: 1, c: cap), Px(x: 7, y: 2, w: 10, h: 2, c: cap), Px(x: 6, y: 4, w: 12, h: 2, c: cap), Px(x: 6, y: 6, w: 12, h: 1, c: capd),
             Px(x: 8, y: 3, w: 1, h: 1, c: spot), Px(x: 13, y: 2, w: 1, h: 1, c: spot), Px(x: 15, y: 4, w: 1, h: 1, c: spot),
             Px(x: 22, y: 10, w: 2, h: 4, c: stem), Px(x: 20, y: 8, w: 6, h: 2, c: cap), Px(x: 20, y: 10, w: 6, h: 1, c: capd),
             Px(x: 0, y: 13, w: 32, h: 1, c: grass), Px(x: 0, y: 14, w: 32, h: 2, c: soil)]
    if s == .atRisk {
        p += [Px(x: 7, y: 7, w: 1, h: 2, c: Color(hex: 0xE9F6F8)), Px(x: 12, y: 7, w: 1, h: 1, c: Color(hex: 0xE9F6F8)), Px(x: 16, y: 7, w: 1, h: 2, c: Color(hex: 0xE9F6F8))]
    }
    return p
}

// MARK: - Вигляд

struct MohoWidgetView: View {
    let entry: MohoEntry
    @Environment(\.widgetFamily) var family

    var bg: Color { entry.state == .atRisk ? Color(hex: 0x17282B) : Color(hex: 0x1E2C14) }
    var msg: String {
        switch entry.state {
        case .done: return "Ціль виконано"
        case .atRisk: return "Збережи стрік!"
        case .none: return "Почни стрік!"
        }
    }
    var msgColor: Color { entry.state == .atRisk ? Color(hex: 0xFF9D84) : Color(hex: 0xC3D98A) }
    var barColor: Color { entry.state == .atRisk ? Color(hex: 0x6FB3B8) : Color(hex: 0x86AD52) }

    var body: some View {
        let content = VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                PixelArt(cols: 12, rows: 12, px: flame(entry.state)).frame(width: 40, height: 40)
                Text("\(entry.streak)")
                    .font(.custom("PressStart2P-Regular", size: 28))
                    .foregroundColor(Color(hex: 0xEEF3DC))
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
            }
            Text(msg)
                .font(.custom("PixelifySans-Regular", size: 16))
                .foregroundColor(msgColor)
                .lineLimit(1).minimumScaleFactor(0.7)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color(hex: 0x0E1509))
                    Rectangle().fill(barColor).frame(width: g.size.width * min(1, CGFloat(entry.todayXp) / CGFloat(entry.goal)))
                }
            }.frame(height: 8)
            if family != .systemSmall {
                Text("Сьогодні \(entry.todayXp) з \(entry.goal) XP")
                    .font(.custom("PixelifySans-Regular", size: 13))
                    .foregroundColor(Color(hex: 0xA6B68B))
            }
            PixelArt(cols: 32, rows: 16, px: mushrooms(entry.state)).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Стрік \(entry.streak) днів. \(msg)")

        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) { bg }
        } else {
            content.padding().background(bg)
        }
    }
}

@main
struct MohoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MohoWidget", provider: Provider()) { entry in
            MohoWidgetView(entry: entry)
        }
        .configurationDisplayName("Стрік")
        .description("Скільки днів поспіль ви вчитеся в Мохомові.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
