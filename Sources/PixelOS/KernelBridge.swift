import Foundation
import Combine
import SwiftUI
import PixelCore

/// Observable Swift facade over the Objective-C kernel, karma store and chime engine.
final class KernelBridge: ObservableObject {
    private let kernel = PXKernel.shared()
    let store = PXKarmaStore.shared()
    let chime = PXChime.shared()

    @Published private(set) var stateVersion: Int = 0
    @Published private(set) var karmaVersion: Int = 0

    var processes: [PXProcess] { kernel.processes }
    var windows: [PXWindow] { kernel.openWindows }

    var merit: Int { store.merit }
    var streakDays: Int { store.streakDays }

    func isRunning(_ appId: String) -> Bool {
        kernel.openWindows.contains { $0.appIdentifier == appId }
    }

    func open(_ appId: String) {
        kernel.open(appId)
        bumpState()
    }

    func close(_ windowId: String) {
        kernel.closeWindow(windowId)
        bumpState()
    }

    func focus(_ windowId: String) {
        kernel.focusWindow(windowId)
        bumpState()
    }

    func move(_ windowId: String, toX x: Double, y: Double) {
        kernel.moveWindow(windowId, toX: x, y: y)
        bumpState()
    }

    private func bumpState() {
        stateVersion &+= 1
    }

    func bumpKarma() {
        karmaVersion &+= 1
    }

    // MARK: - Karma actions

    func recordZazen(minutes: Int) {
        store.recordZazen(minutes: minutes)
        bumpKarma()
    }

    func recordSutra() {
        store.recordSutra()
        bumpKarma()
    }

    @discardableResult
    func recordKoan(_ id: String) -> Bool {
        let isNew = store.recordKoan(id)
        bumpKarma()
        return isNew
    }

    func recordBell() {
        store.recordBell()
        bumpKarma()
    }

    func isChecked(_ id: String) -> Bool {
        store.isChecked(id)
    }

    func setChecked(_ id: String, checked: Bool) {
        store.setChecked(checked, practice: id)
        bumpKarma()
    }

    func isKoanSeen(_ id: String) -> Bool {
        store.isKoanSeen(id)
    }
}
