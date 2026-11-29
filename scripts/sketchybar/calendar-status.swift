import EventKit
import Foundation

// Query the local calendar store with EventKit, following zigotica's approach.
// https://github.com/zigotica/macos-calendar-events
let store = EKEventStore()
if CommandLine.arguments.dropFirst().isEmpty {
    do {
        guard try await store.requestFullAccessToEvents() else {
            FileHandle.standardError.write(Data("Calendar access was denied.\n".utf8))
            exit(1)
        }
        print("Calendar access granted.")
        exit(0)
    } catch {
        FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
        exit(1)
    }
}

guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { exit(0) }

let now = Date()
let calendar = Calendar.current
let today = calendar.startOfDay(for: now)
guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) else { exit(0) }

let selectionFile = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent(".config/sketchybar/calendars.txt")
let names = Set((try? String(contentsOf: selectionFile, encoding: .utf8))?
    .components(separatedBy: .newlines)
    .map { $0.trimmingCharacters(in: .whitespaces) }
    .filter { !$0.isEmpty } ?? [])
let calendars = names.isEmpty ? nil : store.calendars(for: .event).filter { names.contains($0.title) }
if calendars?.isEmpty == true { exit(0) }

let predicate = store.predicateForEvents(withStart: today, end: tomorrow, calendars: calendars)
let events = store.events(matching: predicate)
    .filter {
        !$0.isAllDay && $0.status != .canceled && $0.startDate >= today
            && $0.startDate < tomorrow && $0.endDate > now
    }
    .sorted { $0.startDate < $1.startDate }

if let event = events.first, let start = event.startDate, let end = event.endDate {
    let title = (event.title ?? "").split(whereSeparator: \.isWhitespace).joined(separator: " ")
    let inProgress = start <= now
    let deadline = inProgress ? end : start
    let minutes = max(1, Int(ceil(deadline.timeIntervalSince(now) / 60)))
    let isHebrew = title.range(of: #"[\p{Script=Hebrew}&&\p{Letter}]"#, options: .regularExpression) != nil
    let minuteUnit = isHebrew ? " דק׳" : "m"
    let hourUnit = isHebrew ? " ש׳" : "h"
    let remaining = minutes > 61
        ? "\(minutes / 60)\(hourUnit) \(minutes % 60)\(minuteUnit)"
        : "\(minutes)\(minuteUnit)"
    let prefix = isHebrew
        ? (inProgress ? "זמן לסיום" : "בעוד")
        : (inProgress ? "Ends in" : "In")
    print("\(prefix) \(remaining)  \(title.isEmpty ? "Untitled event" : title)")
}
