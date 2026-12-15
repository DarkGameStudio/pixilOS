import Foundation
import Combine
import SwiftUI
import PixelCore

/// Keeps the meditation timer alive even when the Zazen window is closed.
final class ZazenEngine: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var remainingSeconds = 300
    @Published private(set) var selectedMinutes = 5
    @Published private(set) var completedSessions = 0
    @Published private(set) var hasPaused = false
    @Published var completionMessage: String? = nil

    private let bridge: KernelBridge
    private var timer: Timer?
    private var endDate: Date?
    private var startedAt: Date?
    private var sessionMinutes = 5

    init(bridge: KernelBridge) {
        self.bridge = bridge
    }

    func select(minutes: Int) {
        guard !isRunning, !hasPaused else { return }
        selectedMinutes = minutes
        remainingSeconds = minutes * 60
    }

    func toggle() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        if !hasPaused {
            sessionMinutes = selectedMinutes
            remainingSeconds = sessionMinutes * 60
            bridge.chime.playBell()
        }
        hasPaused = false
        startedAt = Date()
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        isRunning = true
        timer?.invalidate()
        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func pause() {
        guard isRunning else { return }
        tick()
        guard isRunning else { return }
        timer?.invalidate()
        timer = nil
        isRunning = false
        hasPaused = true
        endDate = nil
        startedAt = nil
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        hasPaused = false
        endDate = nil
        startedAt = nil
        remainingSeconds = selectedMinutes * 60
    }

    private func tick() {
        guard isRunning, let end = endDate else { return }
        let rem = max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
        if rem != remainingSeconds {
            remainingSeconds = rem
        }
        if rem <= 0 {
            complete()
        }
    }

    private func complete() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        hasPaused = false
        endDate = nil
        startedAt = nil

        let minutes = sessionMinutes
        remainingSeconds = selectedMinutes * 60
        completedSessions += 1
        bridge.recordZazen(minutes: minutes)
        bridge.chime.playWoodenFish()

        let message = "一坐圆满 · 功德 +\(minutes * 2)"
        completionMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
            if self?.completionMessage == message {
                self?.completionMessage = nil
            }
        }
    }

    /// 4s inhale, 2s hold, 6s exhale. Returns the label and a scale in 0.78...1.12.
    func breath(at date: Date) -> (label: String, scale: CGFloat) {
        guard isRunning, let start = startedAt else {
            return ("静候", hasPaused ? 0.82 : 0.78)
        }
        let t = date.timeIntervalSince(start).truncatingRemainder(dividingBy: 12)
        if t < 4 {
            return ("吸气", 0.78 + 0.34 * smooth(t / 4))
        } else if t < 6 {
            return ("屏息", 1.12)
        } else {
            return ("呼气", 1.12 - 0.34 * smooth((t - 6) / 6))
        }
    }

    private func smooth(_ p: Double) -> CGFloat {
        let x = min(max(p, 0.0), 1.0)
        return CGFloat(x * x * (3.0 - 2.0 * x))
    }

    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}
