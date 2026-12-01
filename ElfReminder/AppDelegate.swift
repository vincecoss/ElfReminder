import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateDisplay()
        buildMenu()
        scheduleTimer()
    }

    // MARK: - Events

    private func currentEvents() -> [(emoji: String, days: Int)] {
        var events: [(emoji: String, days: Int)] = [
            ("🎄", daysUntilChristmas()),
            ("☕", daysUntilMay20()),
            ("🧗", daysUntilJune22()),
            ("🧘", daysUntilSept8()),
            ("🍓", daysUntilMarch25()),
            ("👑", daysUntilApril21()),
            ("🎣", daysUntilJanuary24()),
            ("🎂", daysUntilFebruary1()),
        ]

        if let days = daysUntilSept8_2029() {
            events.append(("💣", days))
        }

        return events
    }

    // MARK: - Display

    private func updateDisplay() {
        let events = currentEvents()

        // If any event is today, show it instead of the Christmas countdown
        if let todayEvent = events.first(where: { $0.days == 0 }) {
            if let button = statusItem.button {
                button.title = "\(todayEvent.emoji) Today!"
            }
            return
        }

        let days = daysUntilChristmas()
        let title: String
        if days == 1 {
            title = "🎄 1 day"
        } else {
            title = "🎄 \(days) days"
        }

        if let button = statusItem.button {
            button.title = title
        }
    }

    // MARK: - Menu

    private func buildMenu() {
        let menu = NSMenu()

        let events = currentEvents().sorted { $0.days < $1.days }

        for event in events {
            let title: String
            if event.days == 0 {
                title = "\(event.emoji) is today!"
            } else {
                title = "\(event.days) day\(event.days == 1 ? "" : "s") until \(event.emoji)"
            }
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.isEnabled = false
            menu.addItem(item)
        }

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    // MARK: - Timer

    private func scheduleTimer() {
        // Refresh at midnight and every hour as a safety net
        timer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            self?.updateDisplay()
            self?.buildMenu()
        }
    }

    // MARK: - Calculation

    private func daysUntil(month: Int, day: Int) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)

        var components = DateComponents()
        components.month = month
        components.day = day
        components.year = year

        guard var target = calendar.date(from: components) else { return 0 }

        if calendar.compare(now, to: target, toGranularity: .day) == .orderedDescending {
            components.year = year + 1
            target = calendar.date(from: components) ?? target
        }

        let startOfToday = calendar.startOfDay(for: now)
        let startOfTarget = calendar.startOfDay(for: target)
        let diff = calendar.dateComponents([.day], from: startOfToday, to: startOfTarget)
        return max(diff.day ?? 0, 0)
    }

    private func daysUntilChristmas() -> Int { daysUntil(month: 12, day: 25) }
    private func daysUntilMay20() -> Int { daysUntil(month: 5, day: 20) }
    private func daysUntilJune22() -> Int { daysUntil(month: 6, day: 22) }
    private func daysUntilMarch25() -> Int { daysUntil(month: 3, day: 25) }
    private func daysUntilSept8() -> Int { daysUntil(month: 9, day: 8) }
    private func daysUntilApril21() -> Int { daysUntil(month: 4, day: 21) }
    private func daysUntilJanuary24() -> Int { daysUntil(month: 1, day: 24) }
    private func daysUntilFebruary1() -> Int { daysUntil(month: 2, day: 1) }

    // One-shot date: disappears once past, unlike the yearly ones above
    private func daysUntil(year: Int, month: Int, day: Int) -> Int? {
        let calendar = Calendar.current

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day

        guard let target = calendar.date(from: components) else { return nil }

        let startOfToday = calendar.startOfDay(for: Date())
        let startOfTarget = calendar.startOfDay(for: target)
        guard let diff = calendar.dateComponents([.day], from: startOfToday, to: startOfTarget).day,
              diff >= 0 else { return nil }
        return diff
    }

    private func daysUntilSept8_2029() -> Int? { daysUntil(year: 2029, month: 9, day: 8) }

    // MARK: - Actions

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
