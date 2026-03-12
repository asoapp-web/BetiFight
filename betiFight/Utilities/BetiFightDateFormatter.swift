import Foundation

final class BetiFightDateFormatter {
    static let shared = BetiFightDateFormatter()

    private let dateFormatter: DateFormatter
    private let timeFormatter: DateFormatter
    private let dateTimeFormatter: DateFormatter
    private let relativeFormatter: RelativeDateTimeFormatter

    enum Style {
        case date
        case time
        case dateTime
        case relative
        case shortDate
        case matchDate
        case sectionDate
    }

    private init() {
        dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none

        timeFormatter = DateFormatter()
        timeFormatter.dateStyle = .none
        timeFormatter.timeStyle = .short

        dateTimeFormatter = DateFormatter()
        dateTimeFormatter.dateStyle = .medium
        dateTimeFormatter.timeStyle = .short

        relativeFormatter = RelativeDateTimeFormatter()
        relativeFormatter.unitsStyle = .full
    }

    func format(date: Date, style: Style) -> String {
        switch style {
        case .date:
            return dateFormatter.string(from: date)
        case .time:
            return timeFormatter.string(from: date)
        case .dateTime:
            return dateTimeFormatter.string(from: date)
        case .relative:
            return relativeFormatter.localizedString(for: date, relativeTo: Date())
        case .shortDate:
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        case .matchDate:
            if date.bfIsToday {
                return "Today"
            } else if date.bfIsTomorrow {
                return "Tomorrow"
            } else if date.bfIsYesterday {
                return "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM d, yyyy"
                return formatter.string(from: date)
            }
        case .sectionDate:
            if date.bfIsToday {
                return "Today"
            } else if date.bfIsTomorrow {
                return "Tomorrow"
            } else if date.bfIsYesterday {
                return "Yesterday"
            } else {
                let formatter = DateFormatter()
                formatter.dateFormat = "EEEE, MMM d"
                return formatter.string(from: date)
            }
        }
    }
}
