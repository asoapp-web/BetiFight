import Foundation

extension Date {
    func bfFormatted(style: BetiFightDateFormatter.Style) -> String {
        BetiFightDateFormatter.shared.format(date: self, style: style)
    }

    var bfIsToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var bfIsTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }

    var bfIsYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    func bfStartOfDay() -> Date {
        Calendar.current.startOfDay(for: self)
    }

    func bfEndOfDay() -> Date {
        Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: self) ?? self
    }

    var bfRelativeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
