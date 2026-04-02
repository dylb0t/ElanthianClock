import Foundation

struct ElanthianAnchor: Codable, Equatable {
    var earthDate: Date
    var year: Int
    var dayOfYear: Int
    var roisaenOfDay: Int

    static let referenceFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    /// Default anchor uses an old but timestamped forum/log reference so the app is usable immediately.
    /// Users can replace this in Settings with a more recent TIME output for exact live alignment.
    static let `default` = ElanthianAnchor(
        earthDate: referenceFormatter.date(from: "2016-05-02T01:00:00Z")!,
        year: 419,
        dayOfYear: 313,
        roisaenOfDay: 315 // approx. approaching Starwatch around 9:00 PM EDT forum note
    )
}

struct ElanthianMoment: Equatable {
    let totalDaysSinceVictory: Int
    let year: Int
    let dayOfYear: Int
    let monthIndex: Int
    let dayOfMonth: Int
    let season: String
    let yearName: String
    let monthName: String
    let anduName: String
    let anduIndex: Int
    let anlasName: String
    let anlasIndex: Int
    let elanthianHour: Int
    let roisaen: Int
    let roisaenOfDay: Int
    let shortDaypart: String
    let longDaypart: String

    var compactText: String {
        "\(monthName.prefix(3)) \(dayOfMonth), \(String(format: "%02d", elanthianHour)):\(String(format: "%02d", roisaen))"
    }

    var detailedTime: String {
        "\(anlasName) • hour \(elanthianHour) • \(roisaen) roisaen"
    }

    var detailedDate: String {
        "\(dayOfMonth) \(monthName), Year of the \(yearName) (\(year) VL)"
    }
}

enum ElanthianCalendar {
    static let secondsPerRoisan: TimeInterval = 60
    static let roisaenPerAnlas = 30
    static let anlaenPerDay = 12
    static let roisaenPerDay = roisaenPerAnlas * anlaenPerDay // 360
    static let daysPerAndu = 4
    static let daysPerMonth = 40
    static let daysPerYear = 400

    static let monthNames = [
        "Akroeg",
        "Ka'len",
        "Lirisa",
        "Shorka",
        "Uthmor",
        "Arhat",
        "Moliko",
        "Skullcleaver",
        "Dolefaren",
        "Nissa"
    ]

    static let yearNames = [
        "Silver Unicorn",
        "Bronze Wyvern",
        "Golden Panther",
        "Amber Phoenix",
        "Iron Toad",
        "Emerald Dolphin",
        "Crystal Snow Hare"
    ]

    static let anlasNames = [
        "Anduwen",
        "Starwatch",
        "Asketi's Hunt",
        "Berengaria's Touch",
        "Hodierna's Blessing",
        "Peri'el's Watch",
        "Dergati's Bane",
        "Firulf's Flame",
        "Tamsine's Toil",
        "Meraud's Cloak",
        "Phelim's Vigil",
        "Revelfae"
    ]

    static let anduNames = [
        "Kertandu",
        "Hodandu",
        "Evandu",
        "Truffandu",
        "Havrandu",
        "Elandu",
        "Chandu",
        "Glythandu",
        "Faeandu",
        "Tamsandu"
    ]

    static func currentMoment(now: Date = Date(), anchor: ElanthianAnchor) -> ElanthianMoment {
        let elapsedSeconds = Int((now.timeIntervalSince1970 - anchor.earthDate.timeIntervalSince1970).rounded(.down))
        let anchorTotalRoisaen = anchor.year * daysPerYear * roisaenPerDay + anchor.dayOfYear * roisaenPerDay + anchor.roisaenOfDay
        let totalRoisaen = anchorTotalRoisaen + Int(floor(Double(elapsedSeconds) / secondsPerRoisan))

        let totalDaysSinceVictory = floorDiv(totalRoisaen, roisaenPerDay)
        let roisaenOfDay = positiveMod(totalRoisaen, roisaenPerDay)
        let year = floorDiv(totalDaysSinceVictory, daysPerYear)
        let dayOfYear = positiveMod(totalDaysSinceVictory, daysPerYear)
        let monthIndex = dayOfYear / daysPerMonth
        let dayOfMonth = (dayOfYear % daysPerMonth) + 1
        let anduIndex = (dayOfMonth - 1) / daysPerAndu
        let anlasIndex = roisaenOfDay / roisaenPerAnlas
        let roisaenWithinAnlas = roisaenOfDay % roisaenPerAnlas
        let elanthianHour = roisaenOfDay / 15

        return ElanthianMoment(
            totalDaysSinceVictory: totalDaysSinceVictory,
            year: year,
            dayOfYear: dayOfYear,
            monthIndex: monthIndex,
            dayOfMonth: dayOfMonth,
            season: season(for: dayOfYear),
            yearName: yearNames[positiveMod(year, yearNames.count)],
            monthName: monthNames[monthIndex],
            anduName: anduNames[anduIndex],
            anduIndex: anduIndex,
            anlasName: anlasNames[anlasIndex],
            anlasIndex: anlasIndex,
            elanthianHour: elanthianHour,
            roisaen: roisaenWithinAnlas,
            roisaenOfDay: roisaenOfDay,
            shortDaypart: shortDaypart(for: roisaenOfDay),
            longDaypart: longDaypart(for: roisaenOfDay)
        )
    }

    static func season(for dayOfYear: Int) -> String {
        switch dayOfYear {
        case 50..<150:
            return "Spring"
        case 150..<250:
            return "Summer"
        case 250..<350:
            return "Fall"
        default:
            return "Winter"
        }
    }

    static func shortDaypart(for roisaenOfDay: Int) -> String {
        switch roisaenOfDay {
        case 0..<30: return "Dawn"
        case 30..<60: return "Early morning"
        case 60..<90: return "Mid-morning"
        case 90..<120: return "Late morning"
        case 120..<150: return "Midday"
        case 150..<180: return "Early afternoon"
        case 180..<210: return "Mid-afternoon"
        case 210..<240: return "Dusk"
        case 240..<270: return "Sunset"
        case 270..<300: return "Early evening"
        case 300..<330: return "Evening"
        case 330..<345: return "Late evening"
        default: return "Night"
        }
    }

    static func longDaypart(for roisaenOfDay: Int) -> String {
        switch roisaenOfDay {
        case 0..<30: return "It is currently dawn."
        case 30..<60: return "It is currently early morning."
        case 60..<90: return "It is currently mid-morning."
        case 90..<120: return "It is currently late morning."
        case 120..<150: return "It is currently midday."
        case 150..<180: return "It is currently early afternoon."
        case 180..<210: return "It is currently mid-afternoon."
        case 210..<240: return "It is currently dusk."
        case 240..<270: return "It is currently sunset."
        case 270..<300: return "It is currently early evening."
        case 300..<330: return "It is currently evening."
        case 330..<345: return "It is currently late evening."
        default: return "It is currently night."
        }
    }

    private static func floorDiv(_ lhs: Int, _ rhs: Int) -> Int {
        let q = lhs / rhs
        let r = lhs % rhs
        return r >= 0 ? q : q - 1
    }

    private static func positiveMod(_ lhs: Int, _ rhs: Int) -> Int {
        let r = lhs % rhs
        return r >= 0 ? r : r + rhs
    }
}
